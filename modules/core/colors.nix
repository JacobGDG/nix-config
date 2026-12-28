{
  flake.modules.homeManager.core = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.colorScheme;
    themes = {
      everforest-dark = import ./themes/_everforest-dark.nix {inherit pkgs;};
      gruvbox-dark = import ./themes/_gruvbox-dark.nix {inherit pkgs;};
    };
  in {
    options.colorScheme = {
      theme = lib.mkOption {
        type = lib.types.raw;
        default = themes.gruvbox-dark;
        defaultText = lib.literalExpression "config.lib.colors.themes.gruvbox-dark";
        description = "Theme the other colorScheme options default to; pick one from `config.lib.colors.themes`.";
      };

      name = lib.mkOption {
        type = lib.types.str;
        default = cfg.theme.name;
        description = "Human-readable name of the colour scheme.";
      };

      slug = lib.mkOption {
        type = lib.types.str;
        readOnly = true;
        default = lib.replaceStrings [" "] [""] cfg.name;
        defaultText = lib.literalMD "`name` without spaces";
        description = "The scheme name as an identifier, e.g. for file names.";
      };

      variant = lib.mkOption {
        type = lib.types.enum ["dark" "light"];
        default = cfg.theme.variant;
        description = "Whether the scheme is dark or light.";
      };

      nvim.colorscheme = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = cfg.theme.nvim.colorscheme or null;
        description = "Native Neovim colorscheme for the scheme; when null, Neovim applies `palette` as a Base16/Base24 scheme.";
      };

      iconTheme = {
        name = lib.mkOption {
          type = lib.types.str;
          default = cfg.theme.iconTheme.name;
          description = "Icon theme to pair with the scheme.";
        };

        package = lib.mkOption {
          type = lib.types.package;
          default = cfg.theme.iconTheme.package;
          defaultText = lib.literalExpression "config.colorScheme.theme.iconTheme.package";
          description = "Package providing the icon theme.";
        };
      };

      palette = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        description = "Base24 colour palette. Each colour defaults to the theme's, so single colours can be overridden.";
      };

      paletteRgb = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        readOnly = true;
        default = lib.mapAttrs (_: color:
          lib.concatMapStringsSep "," toString (config.lib.colors.rgb color))
        cfg.palette;
        defaultText = lib.literalMD "`palette` as `\"r,g,b\"` strings";
        description = "The palette as comma-separated decimal RGB, e.g. for kdeglobals.";
      };
    };

    config.colorScheme.palette = lib.mapAttrs (_: lib.mkDefault) cfg.theme.palette;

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
      inherit themes;

      rgb = color: map (i: lib.fromHexString (lib.substring i 2 color)) [0 2 4];

      withHash = color: "#${color}";

      mix = from: to: amount:
        lib.concatMapStrings byte
        (lib.zipListsWith (a: b: a + (b - a) * amount) (rgb from) (rgb to));
    };
  };
}
