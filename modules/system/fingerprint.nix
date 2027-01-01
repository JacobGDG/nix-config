{
  persist = {
    directories = [
      "/var/lib/fprint"
    ];
  };

  flake.modules.nixos.fingerprint = {
    services.fprintd = {
      enable = true;
      enablePam = false;
    };

    security.pam.services = {
      greetd.fprintAuth = true;
      hyprlock.fprintAuth = true;
      login.fprintAuth = true;
      polkit-1.fprintAuth = true;
      sudo.fprintAuth = true;
      su.fprintAuth = true;
    };
  };

  flake.modules.homeManager.fingerprint = {
    programs.hyprlock.settings.auth.fingerprint = {
      enabled = true;
      ready_message = "Scan fingerprint to unlock";
      present_message = "Scanning...";
    };
  };
}
