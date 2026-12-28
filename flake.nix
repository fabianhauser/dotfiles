{
  nixConfig = {
    extra-substituters = "https://attic.qo.is/dotfiles";
    extra-trusted-public-keys = "dotfiles:KpLi0qe5O5rb8E8N8vntZWBDqFwG3Ksx4AFGizYCLoU=";
  };

  inputs = {
    self.submodules = true;
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ez-configs = {
      url = "github:ehllie/ez-configs";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fcc-unlock = {
      url = "github:fabianhauser/fcc-unlock";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    elephant-goldfish-model = {
      url = "github:google/elephant-goldfish-model";
      flake = false;
    };

    private = {
      url = "./private";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      flake-parts,
      nixpkgs,
      self,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = map (name: inputs.${name}.flakeModule) [
        "treefmt-nix"
        "ez-configs"
        "git-hooks-nix"
      ];
      systems = [
        "x86_64-linux"
      ];
      perSystem =
        {
          config,
          pkgs,
          lib,
          self',
          ...
        }:
        {
          treefmt = {
            programs = {
              nixfmt.enable = true;
              deadnix.enable = true;
              jsonfmt.enable = true;
              yamlfmt.enable = true;
              mdformat = {
                enable = true;
                plugins = pkgs: [
                  (pkgs.mdformat-frontmatter.overridePythonAttrs (old: {
                    postPatch = (old.postPatch or "") + ''
                      substituteInPlace pyproject.toml --replace-fail "flit_core >=2,<4" "flit_core >=2"
                    '';
                  }))
                ];
              };
            };
            settings.global.excludes = [
              "*.jpg"
            ];
          };
          pre-commit = {
            check.enable = false;
            settings.hooks.treefmt = {
              enable = true;
              always_run = true;
            };
          };

          checks =
            with lib;
            concatMapAttrs
              (typeName: concatMapAttrs (objectName: value: { "${typeName}-${objectName}" = value; }))
              {
                inherit (self') devShells;
                nixosConfigurations = mapAttrs (
                  _name: value: value.config.system.build.toplevel
                ) self.nixosConfigurations;
              };

          packages.dotfiles-enroll-tpm = pkgs.callPackage ./packages/dotfiles-enroll-tpm { inherit self; };
          packages.dotfiles-nixos-switch = pkgs.writeShellScriptBin "dotfiles-nixos-switch" ''
            ${pkgs.lib.getExe pkgs.nixos-rebuild} switch --accept-flake-config --sudo --flake .
          '';

          devShells.default = pkgs.mkShellNoCC {
            name = "nix-config-default-shell";
            packages = lib.attrValues {
              inherit (pkgs)
                nixos-rebuild
                nixos-facter
                nix-fast-build
                attic-client
                sops
                ssh-to-age
                nixd
                home-manager
                ;
              inherit (self'.packages) dotfiles-enroll-tpm dotfiles-nixos-switch;
            };
            shellHook = ''
              ${config.pre-commit.installationScript}
            '';
          };

        };
      ezConfigs = {
        root = ./.;
        globalArgs = { inherit inputs; };
        home.users.work.standalone = {
          enable = true;
          pkgs = import nixpkgs {
            system = "x86_64-linux";
            config.allowUnfree = true;
          };
        };
        nixos.hosts =
          with nixpkgs.lib;
          genAttrs [ "speer" "ochsenchopf" "tschingel" ] (const {
            userHomeModules = [
              "fhauser"
            ];
          });
      };
    };
}
