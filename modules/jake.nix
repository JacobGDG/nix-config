{
  persist = {
    users = {
      directories = [
        ".cache/tealdeer"
        ".local/share/PrismLauncher"
      ];
    };
  };

  nixpkgs.allowedUnfreePackages = ["discord" "discord-unwrapped" "pureref"];

  flake.modules.homeManager.jake = {
    pkgs,
    inputs,
    ...
  }: {
    imports = with inputs.self.modules.homeManager; [
      aiAgents
      bark
      cava
      dconf
      devops
      direnv
      firefox
      git
      libreoffice
      mpv
      neovim
      obsidian
      opencode
      qbittorrent
      scripts
      sesh
      spotifyPlayer
      starship
      thunderbird
      tmux
      tmuxifier
      udiskie
      zsh
    ];

    home = {
      username = "jake";
      homeDirectory = "/home/jake";

      packages = with pkgs; [
        blender
        bottom
        discord
        fzf
        gh
        htop
        jq
        just
        mumble
        pre-commit
        prismlauncher
        ripsecrets
        rpi-imager
        tealdeer
        tomato-c
        tree
        ttyper
        watch
        yq
        unstable.pureref
      ];
    };

    programs = {
      ripgrep.enable = true;
    };
  };
}
