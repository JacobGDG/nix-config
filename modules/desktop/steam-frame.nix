{
  flake.modules.nixos.steamFrame = {pkgs, ...}: {
    programs.steam.remotePlay.openFirewall = true;

    boot.extraModprobeConfig = ''
      options cfg80211 ieee80211_regdom=GB
    '';

    environment.systemPackages = [pkgs.iw];
  };
}
