{
  flake.modules.nixos."nixosConfigurations/hobbiton" = {pkgs, ...}: let
    # The Synaptics touchpad sometimes isn't ready when i2c_hid_acpi probes it
    # at boot ("Failed to fetch the HID Descriptor"), and nothing retries.
    # Reload the driver until the HID device shows up; systemd handles retries.
    # journalctl -k -b | grep MSFT0004
    fix-touchpad = pkgs.writeShellApplication {
      name = "fix-touchpad";
      runtimeInputs = with pkgs; [
        kmod
      ];
      text = ''
        shopt -s nullglob
        touchpad=/sys/bus/i2c/devices/i2c-MSFT0004:00

        touchpad_present() {
          local hid_devices=("$touchpad"/0018:*)
          (( ''${#hid_devices[@]} > 0 ))
        }

        if touchpad_present; then
          echo "touchpad present"
          exit 0
        fi

        # Fail so systemd restarts us; the next run checks whether this worked
        echo "touchpad missing, reloading i2c_hid_acpi"
        modprobe -r i2c_hid_acpi || true
        modprobe i2c_hid_acpi
        exit 1
      '';
    };
    touchpad-hard-reset-notify = pkgs.writeShellApplication {
      name = "touchpad-hard-reset-notify";
      runtimeInputs = with pkgs; [
        libnotify
      ];
      text = ''
        while [ "$(systemctl show -P ActiveState fix-touchpad.service)" = activating ]; do
          sleep 2
        done

        if systemctl is-failed --quiet fix-touchpad.service; then
          notify-send -a "Touchpad" -u critical "Touchpad failed to start" \
            "Reloading the driver didn't help. Shut down, unplug the charger, hold the power button for 15-30 seconds, then boot."
        fi
      '';
    };
  in {
    systemd.services.fix-touchpad = {
      description = "Reload touchpad driver if it failed to probe";
      wantedBy = ["multi-user.target"];
      startLimitBurst = 2;
      startLimitIntervalSec = 60;
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${fix-touchpad}/bin/fix-touchpad";
        Restart = "on-failure";
        RestartSec = 2;
      };
    };
    # fix-touchpad gives up before anyone logs in, so check for its failure
    # once the desktop session is up, where notify-send can reach the user
    systemd.user.services.touchpad-hard-reset-notify = {
      description = "Tell the user to power off fully if fix-touchpad gave up";
      wantedBy = ["graphical-session.target"];
      after = ["graphical-session.target"];
      partOf = ["graphical-session.target"];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${touchpad-hard-reset-notify}/bin/touchpad-hard-reset-notify";
      };
    };
  };
}
