{
  persist = {
    directories = [
      "/var/lib/bluetooth"
    ];
  };

  flake.modules.nixos.bluetooth = {
    hardware.bluetooth.enable = true;
  };
}
