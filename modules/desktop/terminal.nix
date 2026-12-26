{
  flake.modules.homeManager.terminal = {
    config,
    lib,
    ...
  }: {
    programs.kitty = {
      enable = true;

      settings = {
        font_size = 8;
        font_family = "JetBrainsMono NF";
        copy_on_select = "yes";
        cursor_shape = "block";
        cursor_blink_interval = 0;
        enable_audio_bell = "no";
        shell = "zsh";
        editor = "nvim";
        window_padding_width = 0;
        # otherwise a maximized state in ~/.cache/kitty is replayed on every new window
        remember_window_size = "no";
        enabled_layouts = "vertical";
        confirm_os_window_close = 0;

        background = "#${config.colorScheme.palette.base00}";
        foreground = "#${config.colorScheme.palette.base05}";

        selection_background = "#${config.colorScheme.palette.base02}";
        selection_foreground = "#${config.colorScheme.palette.base05}";

        color0 = "#${config.colorScheme.palette.base01}";
        color1 = "#${config.colorScheme.palette.base08}";
        color2 = "#${config.colorScheme.palette.base0B}";
        color3 = "#${config.colorScheme.palette.base0A}";
        color4 = "#${config.colorScheme.palette.base0D}";
        color5 = "#${config.colorScheme.palette.base0E}";
        color6 = "#${config.colorScheme.palette.base0C}";
        color7 = "#${config.colorScheme.palette.base06}";

        color8 = "#${config.colorScheme.palette.base02}";
        color9 = "#${config.colorScheme.palette.base12}";
        color10 = "#${config.colorScheme.palette.base14}";
        color11 = "#${config.colorScheme.palette.base13}";
        color12 = "#${config.colorScheme.palette.base16}";
        color13 = "#${config.colorScheme.palette.base17}";
        color14 = "#${config.colorScheme.palette.base15}";
        color15 = "#${config.colorScheme.palette.base07}";
      };
    };
  };
}
