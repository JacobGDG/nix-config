{
  flake.modules.homeManager.core = {pkgs, lib, ...}: {
    fonts.fontconfig.enable = true;

    home.packages = with pkgs; [
      bc
      nerd-fonts.jetbrains-mono
      ruby
      unzip
    ] ++ lib.optionals stdenv.hostPlatform.isLinux [
      sshfs
      wl-clipboard
    ];
  };
}
