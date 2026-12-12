{
  flake.modules.homeManager.core = {
    config,
    lib,
    ...
  }: {
    options.colorScheme = {
      palette = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = {
          # tinted-theming base24 gruvbox-dark
          base00 = "282828";
          base01 = "3c3836";
          base02 = "504945";
          base03 = "665c54";
          base04 = "928374";
          base05 = "ebdbb2";
          base06 = "fbf1c7";
          base07 = "f9f5d7";
          base08 = "cc241d";
          base09 = "d65d0e";
          base0A = "d79921";
          base0B = "98971a";
          base0C = "689d6a";
          base0D = "458588";
          base0E = "b16286";
          base0F = "9d0006";
          base10 = "2a2520";
          base11 = "1d1d1d";
          base12 = "fb4934";
          base13 = "fabd2f";
          base14 = "b8bb26";
          base15 = "8ec07c";
          base16 = "83a598";
          base17 = "d3869b";
        };
        description = "Base24 colour palette. Defaults to gruvbox-dark.";
      };

      paletteRgb = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        readOnly = true;
        default = lib.mapAttrs (_: color:
          lib.concatMapStringsSep "," toString (config.lib.colors.rgb color))
        config.colorScheme.palette;
        defaultText = lib.literalMD "`palette` as `\"r,g,b\"` strings";
        description = "The palette as comma-separated decimal RGB, e.g. for kdeglobals.";
      };
    };

    config.lib.colors = let
      clamp = n:
        if n < 0
        then 0
        else if n > 255
        then 255
        else n;
      byte = n: let
        value = lib.toHexString (clamp (builtins.floor (n + 0.5)));
      in
        lib.toLower (
          if builtins.stringLength value == 1
          then "0${value}"
          else value
        );
    in rec {
      rgb = color: map (i: lib.fromHexString (lib.substring i 2 color)) [0 2 4];

      withHash = color: "#${color}";

      mix = from: to: amount:
        lib.concatMapStrings byte
        (lib.zipListsWith (a: b: a + (b - a) * amount) (rgb from) (rgb to));
    };
  };
}
