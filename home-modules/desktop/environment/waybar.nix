{
  lib,
  config,
  ...
}:
let
  inherit (lib) mkIf;
  cfg = config.dotfiles.desktop;
  rainbowColors = [
    "base08"
    "base09"
    "base0A"
    "base0B"
    "base0C"
    "base0D"
    "base0E"
    "base0F"
    "base07"
    "base06"
  ];
  workspaceRainbowCss = lib.concatStrings (
    lib.imap0 (n: color: ''
      #workspaces button.workspace-index-${toString n} {
          background-color: alpha(@${color}, 0.4);
          color: @base05;
          border-bottom: 3px solid @${color};
      }
      #workspaces button.workspace-index-${toString n}.focused {
          background-color: @${color};
          color: @base00;
      }
    '') rainbowColors
  );
in
{
  config = mkIf cfg.enable {
    xsession.preferStatusNotifierItems = true;
    wayland.windowManager.sway.config.bars = [ ];

    programs.waybar = {
      enable = true;
      systemd = {
        enable = true;
        targets = [ "tray.target" ];
      };
      settings = [
        {
          position = "top";
          #height =
          modules-left = [
            "sway/mode"
            "sway/workspaces"
          ];
          modules-center = [ "sway/window" ];
          modules-right = [
            "group/system-tray"
            "tray"
            "battery"
            "clock"
          ];
          "group/system-tray" = {
            orientation = "horizontal";
            modules = [
              "idle_inhibitor"
              "backlight"
              "pulseaudio"
            ];
          };
          backlight = {
            format = " {percent}%";
            tooltip = false;
          };
          disk.format = " {percentage_used}%";
          clock = {
            format = "{:%Y-%m-%d %H:%M}";
            tooltip = false;
          };
          "sway/workspaces" = {
            all-outputs = false;
            disable-scroll = true;
            numeric-first = true;
          };

          battery = {
            interval = 60;
            states = {
              warning = 15;
              critical = 10;
            };
            format = " {capacity}% {time}"; # Icon: bolt
            format-discharging = "{icon} {capacity}% {time}";
            format-time = "{H}:{M:02}";
            format-icons = [
              "" # Icon: battery-full
              "" # Icon: battery-three-quarters
              "" # Icon: battery-half
              "" # Icon: battery-quarter
              "" # Icon: battery-empty
            ];
            tooltip = false;
          };

          cpu = {
            interval = "5";
            format = " {usage}% ({load})"; # Icon: microchip
            states = {
              warning = "70";
              critical = "90";
            };
          };

          memory = {
            interval = "5";
            format = " {}%"; # Icon: microchip
            states = {
              warning = "70";
              critical = "90";
            };
          };

          "sway/mode" = {
            format = ''<span style="italic">  {}</span>''; # Icon: expand-arrows-alt
            tooltip = false;
          };

          "sway/window" = {
            format = "{}";
            max-length = "120";
            tooltip = false;
          };

          pulseaudio = {
            scroll-step = 3;
            format = "{icon}  {volume}%";
            format-bluetooth = "{icon}  {volume}%";
            format-muted = "🔇";
            format-icons = {
              headphones = "";
              handsfree = "";
              headset = "";
              phone = "";
              portable = "";
              car = "";
              default = [
                ""
                ""
                ""
              ];
            };
            on-click = "pavucontrol";
          };

          idle_inhibitor = {
            format = "{icon}";
            format-icons = {
              activated = " active";
              deactivated = "";
            };
          };

          tray = {
            icon-size = "21";
            spacing = "10";
          };
        }
      ];

      style = ''
        * {
            border: none;
            border-radius: 0;
            min-height: 0;
            margin: 0;
            padding: 0;
            font-size: 13px;
        }

        window#waybar {
            background-color: transparent;
            color: @base05;
        }

        tooltip {
            background-color: @base01;
            border: 1px solid @base02;
            border-radius: 8px;
        }
        tooltip label { color: @base05; }

        #mode,
        #workspaces,
        #system-tray,
        #tray,
        #battery,
        #clock,
        #window {
            margin: 4px 5px;
            padding: 6px 14px;
            background-color: @base01;
            border-radius: 20px;
            color: @base05;
        }

        #mode {
            color: @base09;
            font-style: italic;
        }

        #window { font-weight: bold; }
        #clock  { font-weight: bold; }

        #workspaces { padding: 4px 6px; }

        #workspaces button {
            min-width: 22px;
            padding: 2px 8px;
            margin: 0 2px;
            border-radius: 14px;
            background-color: transparent;
            color: @base04;
            transition: all 0.2s ease;
        }
        #workspaces button:hover {
            box-shadow: none;
            background-image: none;
        }
        #workspaces button.focused {
            background-color: @base0D;
            color: @base00;
        }
        #workspaces button.urgent {
            animation: blink-critical 1s linear infinite alternate;
        }

        ${workspaceRainbowCss}
        #system-tray { padding: 0 4px; }
        #system-tray #idle_inhibitor,
        #system-tray #backlight,
        #system-tray #pulseaudio {
            padding: 6px 8px;
            background: transparent;
        }
        #idle_inhibitor { color: @base0E; }
        #backlight      { color: @base0A; }
        #pulseaudio     { color: @base0C; }

        #battery          { color: @base0B; }
        #battery.warning  { color: @base09; }
        #battery.critical { color: @base08; }

        @keyframes blink-warning {
            70% { color: @base05; }
            to  { color: @base00; background-color: @base09; }
        }
        @keyframes blink-critical {
            70% { color: @base05; }
            to  { color: @base00; background-color: @base08; }
        }
        #battery.warning.discharging {
            animation: blink-warning 4s linear infinite alternate;
        }
        #battery.critical.discharging {
            animation: blink-critical 3s linear infinite alternate;
        }

        #tray { padding: 4px 10px; }
      '';
    };
  };
}
