{pkgs}: {
  name = "Everforest Dark";
  variant = "dark";
  nvim.colorscheme = "everforest";
  iconTheme = {
    name = "Papirus-Dark";
    package = pkgs.papirus-icon-theme.override {color = "green";};
  };
  # tinted-theming base16 everforest; base10-17 filled from everforest's bg_dim and normal accents
  palette = {
    base00 = "2d353b";
    base01 = "343f44";
    base02 = "475258";
    base03 = "859289";
    base04 = "9da9a0";
    base05 = "d3c6aa";
    base06 = "e6e2cc";
    base07 = "fdf6e3";
    base08 = "e67e80";
    base09 = "e69875";
    base0A = "dbbc7f";
    base0B = "a7c080";
    base0C = "83c092";
    base0D = "7fbbb3";
    base0E = "d699b6";
    base0F = "9da9a0";
    base10 = "232a2e";
    base11 = "1e2326";
    base12 = "e67e80";
    base13 = "dbbc7f";
    base14 = "a7c080";
    base15 = "83c092";
    base16 = "7fbbb3";
    base17 = "d699b6";
  };
}
