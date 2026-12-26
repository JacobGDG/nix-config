{
  flake.modules.homeManager.waybar = {
    config,
    pkgs,
    lib,
    ...
  }: let
    p = config.colorScheme.palette;

    term = class: cmd: "uwsm-app -- kitty --class ${class} ${cmd}";
    refresh = signal: "pkill -RTMIN+${toString signal} waybar";

    notifications = pkgs.writeShellApplication {
      name = "waybar-notifications";
      runtimeInputs = [pkgs.dunst pkgs.jq];
      text = ''
        dunstctl history | jq -c \
          --arg paused "$(dunstctl is-paused)" \
          --argjson waiting "$(dunstctl count waiting)" '
          def esc: gsub("&"; "&amp;") | gsub("<"; "&lt;") | gsub(">"; "&gt;");
          [.data[0][:5][] | "\(.appname.data | esc): \(.summary.data | esc)"] as $recent
          | if $paused == "true" then
              {alt: "paused", class: "paused", header: "Do not disturb, \($waiting) waiting",
               text: (if $waiting > 0 then " \($waiting)" else "" end)}
            else
              {alt: "on", class: "on", header: "Notifications on", text: ""}
            end
          | .tooltip = ([.header] + (if $recent == [] then [] else ["", "Recent"] + $recent end) | join("\n"))
          | del(.header)'
      '';
    };

    toggleWifi = pkgs.writeShellScript "waybar-toggle-wifi" ''
      if ${pkgs.networkmanager}/bin/nmcli radio wifi | grep -q enabled; then
        ${pkgs.networkmanager}/bin/nmcli radio wifi off
      else
        ${pkgs.networkmanager}/bin/nmcli radio wifi on
      fi
    '';

    toggleBluetooth = pkgs.writeShellScript "waybar-toggle-bluetooth" ''
      if bluetoothctl show | grep -q "Powered: yes"; then
        bluetoothctl power off
      else
        bluetoothctl power on
      fi
    '';
  in {
    home.packages = [pkgs.bluetui];

    programs.waybar = {
      enable = true;
      package = pkgs.unstable.waybar;

      style = ''
        @define-color bg #${p.base00};
        @define-color bg1 #${p.base01};
        @define-color bg2 #${p.base02};
        @define-color bg3 #${p.base03};
        @define-color dim #${p.base04};
        @define-color fg #${p.base05};
        @define-color red #${p.base12};
        @define-color orange #${p.base09};
        @define-color yellow #${p.base13};
        @define-color green #${p.base14};
        @define-color aqua #${p.base15};
        @define-color blue #${p.base16};
        @define-color purple #${p.base17};

        * {
          border: none;
          border-radius: 0;
          font-family: "JetBrainsMono Nerd Font";
          font-size: 12px;
          font-weight: 600;
          min-height: 0;
        }

        window#waybar {
          background: transparent;
          color: @fg;
        }

        tooltip {
          background: @bg;
          border: 1px solid @bg2;
          border-radius: 8px;
        }

        tooltip label {
          color: @fg;
        }

        .modules-left,
        .modules-center,
        .modules-right {
          background: alpha(@bg, 0.95);
          border: 1px solid @bg1;
          border-radius: 12px;
          padding: 0 6px;
        }

        .modules-left > widget > *,
        .modules-right > widget > * {
          padding: 0 8px;
        }

        #resources label {
          padding: 0 4px;
        }

        #workspaces button {
          color: @dim;
          border-radius: 8px;
          margin: 4px 1px;
          padding: 0 8px;
        }

        #workspaces button:hover {
          background: @bg1;
        }

        #workspaces button.active {
          color: @bg;
          background: @aqua;
        }

        #workspaces button.urgent {
          color: @bg;
          background: @red;
        }

        #clock { color: @yellow; }
        #idle_inhibitor { color: @dim; }
        #cpu { color: @green; }
        #memory { color: @aqua; }
        #temperature { color: @orange; }
        #disk { color: @blue; }
        #custom-gpu { color: @purple; }
        #custom-notifications { color: @purple; }
        #bluetooth { color: @blue; }
        #pulseaudio, #wireplumber { color: @aqua; }
        #network { color: @purple; }
        #battery { color: @green; }
        #custom-power { color: @red; }

        /* window#waybar prefix outranks the per-module accents above */
        window#waybar .inactive,
        window#waybar .off,
        window#waybar .disabled,
        window#waybar .no-controller,
        window#waybar #bluetooth.on {
          color: @bg3;
        }

        window#waybar .connected,
        window#waybar .charging,
        window#waybar .plugged {
          color: @green;
        }

        window#waybar .activated,
        window#waybar .paused {
          color: @yellow;
        }

        window#waybar .warning {
          color: @orange;
        }

        window#waybar .critical,
        window#waybar .disconnected,
        window#waybar .muted,
        window#waybar .source-muted,
        window#waybar .degraded,
        window#waybar #privacy {
          color: @red;
        }

        window#waybar .critical {
          background: alpha(@red, 0.15);
          border-radius: 8px;
        }

      '';

      settings.mainBar = {
        height = 32;
        margin-top = 3;
        margin-left = 8;
        margin-right = 8;
        layer = "top";
        position = "top";
        spacing = 2;

        modules-left = [
          "clock"
          "idle_inhibitor"
          "custom/wireguard"
          "privacy"
        ];
        modules-center = ["hyprland/workspaces"];
        modules-right = [
          "systemd-failed-units"
          "group/resources"
          "tray"
          "custom/notifications"
          "bluetooth"
          "pulseaudio"
          "wireplumber#source"
          "network"
          "battery"
          "custom/power"
        ];

        clock = {
          format = "{:%H:%M}";
          format-alt = "{:%a %d %b %H:%M}";
          tooltip-format = "<tt>{calendar}</tt>";
          calendar = {
            mode = "month";
            weeks-pos = "left";
            first-day-of-week = 1;
            format = {
              months = "<span color='#${p.base0D}'><b>{}</b></span>";
              weeks = "<span color='#${p.base03}'>W{}</span>";
              weekdays = "<span color='#${p.base0A}'>{}</span>";
              today = "<span color='#${p.base08}'><b><u>{}</u></b></span>";
            };
          };
          actions = {
            on-click-right = "mode";
            on-scroll-up = "shift_down";
            on-scroll-down = "shift_up";
          };
        };

        idle_inhibitor = {
          format = "{icon}";
          format-icons = {
            activated = "󰅶";
            deactivated = "󰾪";
          };
          tooltip-format-activated = "Staying awake";
          tooltip-format-deactivated = "Idling normally";
        };

        "custom/wireguard" = {
          format = "{icon}";
          format-icons = {
            inactive = "󰦞";
            home = "󰚊";
            public = "󰇧";
          };
          return-type = "json";
          exec-if = "command -v wg-waybar";
          exec = "wg-waybar";
          interval = 10;
          signal = 8;
          on-click = "wg-menu";
          on-click-right = "wg-manager down; ${refresh 8}";
        };

        privacy = {};

        "hyprland/workspaces" = {
          format = "{icon}";
          format-icons = {
            "1" = "󰆍";
            "2" = "󰖟";
            "3" = "󱃷";
            "9" = "󰓓";
            "10" = "󰊴";
          };
        };

        systemd-failed-units = {
          hide-on-ok = false;
          format = "󰀦 {nr_failed}";
          format-ok = "󰗠";
          tooltip-format = "Failed units\n{failed_units_list}";
          tooltip-format-ok = "All units ok";
          tooltip-unit-format = "{scope}: {name}";
        };

        "group/resources" = {
          orientation = "horizontal";
          modules = ["cpu" "memory" "temperature" "disk"];
        };

        temperature = {
          hwmon-by-name = "k10temp";
          input-filename = "temp1_input";
          warning-threshold = 90;
          critical-threshold = 95;
          format = "{icon}{temperatureC:>3}°";
          format-icons = ["󱃃" "󰔏" "󱃂"];
          tooltip-format = "CPU {temperatureC}°C";
          on-click = term "btop" "btop";
        };

        disk = {
          paths = ["/"];
          states = {
            warning = 80;
            critical = 90;
          };
          format = "󰋊{percentage_used:>3}%";
          tooltip-format = "{used} / {total} used on {path}";
        };

        cpu = {
          interval = 5;
          states = {
            warning = 70;
            critical = 90;
          };
          format = "󰍛{usage:>3}%";
          on-click = term "btop" "btop";
        };

        memory = {
          interval = 5;
          states = {
            warning = 70;
            critical = 90;
          };
          format = "󰘚{percentage:>3}%";
          tooltip-format = "RAM {used:0.1f} / {total:0.1f} GiB\nSwap {swapUsed:0.1f} / {swapTotal:0.1f} GiB";
          on-click = term "btop" "btop";
        };

        tray = {
          icon-size = 14;
          spacing = 8;
        };

        "custom/notifications" = {
          format = "{icon}{text}";
          format-icons = {
            on = "󰂚";
            paused = "󰂛";
          };
          return-type = "json";
          exec = lib.getExe notifications;
          interval = 10;
          signal = 9;
          on-click = "dunstctl set-paused toggle; ${refresh 9}";
          on-click-right = "dunstctl close-all; ${refresh 9}";
        };

        bluetooth = {
          format = "󰂯";
          format-off = "󰂲";
          format-disabled = "󰂲";
          format-no-controller = "";
          format-connected = "󰂱";
          format-connected-battery = "󰂱{device_battery_percentage:>3}%";
          tooltip-format = "{controller_alias}: {status}";
          tooltip-format-connected = "{device_enumerate}";
          tooltip-format-enumerate-connected = "{device_alias}";
          tooltip-format-enumerate-connected-battery = "{device_alias} {device_battery_percentage}%";
          on-click = term "bluetui" "bluetui";
          on-click-right = "${toggleBluetooth}";
        };

        pulseaudio = {
          format = "{icon}{volume:>3}%";
          format-muted = "󰖁{volume:>3}%";
          format-icons = {
            headphone = "󰋋";
            headset = "󰋎";
            default = ["󰕿" "󰖀" "󰕾"];
          };
          tooltip-format = "{desc}\n{volume}%";
          scroll-step = 5;
          on-click = "pavucontrol";
          on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };

        "wireplumber#source" = {
          node-type = "Audio/Source";
          format = "󰍬{volume:>3}%";
          format-muted = "󰍭{volume:>3}%";
          tooltip-format = "{node_name}\n{volume}%";
          scroll-step = 5;
          on-click = "pavucontrol --tab=4";
          on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
        };

        network = {
          interval = 5;
          format-wifi = "{icon}";
          format-ethernet = "󰈀";
          format-linked = "󰈂";
          format-disconnected = "󰤮";
          format-disabled = "󰤭";
          format-icons = ["󰤯" "󰤟" "󰤢" "󰤥" "󰤨"];
          tooltip-format-wifi = "{essid} ({signalStrength}%)\n{ipaddr}/{cidr} via {gwaddr}\n󰁝 {bandwidthUpBits}  󰁅 {bandwidthDownBits}";
          tooltip-format-ethernet = "{ifname}\n{ipaddr}/{cidr} via {gwaddr}\n󰁝 {bandwidthUpBits}  󰁅 {bandwidthDownBits}";
          tooltip-format-linked = "{ifname}: no IP";
          tooltip-format-disconnected = "Disconnected";
          tooltip-format-disabled = "Wi-Fi off";
          on-click = "nm-menu";
          on-click-right = "${toggleWifi}";
        };

        battery = {
          states = {
            warning = 20;
            critical = 10;
          };
          format = "{icon}{capacity:>3}%";
          format-charging = "󰂄{capacity:>3}%";
          format-plugged = "󰚥{capacity:>3}%";
          format-icons = ["󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹"];
          tooltip-format = "{timeTo}\n{power:.1f} W";
        };

        "custom/power" = {
          format = "󰐥";
          tooltip-format = "System";
          on-click = "walker -m menus:system";
        };
      };
    };

    systemd.user.services.waybar = {
      Install.WantedBy = ["graphical-session.target"];
      Unit = {
        Description = "Waybar Service started through UWSM";
        Documentation = ["man:waybar(1)"];
        After = ["graphical-session.target"];
      };
      Service = {
        Type = "exec";
        ExecStart = "${config.programs.waybar.package}/bin/waybar";
        ExecCondition = "${pkgs.systemd}/lib/systemd/systemd-xdg-autostart-condition \"Hyprland\" \"\" ";
        Restart = "on-failure";
        Slice = "background-graphical.slice";
      };
    };
  };
}
