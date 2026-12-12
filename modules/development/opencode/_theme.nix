{
  palette,
  colors,
}: let
  p = name: colors.withHash palette.${name};
  mix = from: to: amount: colors.withHash (colors.mix from to amount);
  scale = color: {
    "100" = mix color palette.base07 0.65;
    "200" = mix color palette.base07 0.45;
    "300" = mix color palette.base07 0.20;
    "400" = colors.withHash color;
    "500" = mix color palette.base00 0.18;
    "600" = mix color palette.base00 0.36;
    "700" = mix color palette.base00 0.52;
    "800" = mix color palette.base00 0.66;
    "900" = mix color palette.base00 0.78;
  };
  neutral = {
    "100" = p "base05";
    "200" = p "base04";
    "300" = mix palette.base04 palette.base03 0.5;
    "400" = mix palette.base03 palette.base04 0.35;
    "500" = p "base03";
    "600" = p "base02";
    "700" = p "base01";
    "800" = mix palette.base00 palette.base01 0.5;
    "900" = p "base00";
  };
in {
  base = {
    categorical = ["blue" "purple" "green" "orange" "red"];

    text = {
      base = p "base05";
      muted = p "base04";
      faint = p "base03";
      selection = p "base07";
      action = {
        primary = {
          base = p "base16";
          "$hovered" = p "base15";
          "$focused" = p "base00";
          "$pressed" = p "base16";
          "$selected" = p "base15";
          "$disabled" = p "base04";
        };
        secondary = {
          base = p "base17";
          "$hovered" = p "base06";
          "$focused" = p "base00";
          "$disabled" = p "base04";
        };
        destructive = {
          base = p "base00";
          "$hovered" = p "base00";
          "$focused" = p "base00";
          "$disabled" = p "base04";
        };
      };
      formfield = {
        base = p "base05";
        "$hovered" = p "base06";
        "$focused" = p "base16";
        "$pressed" = p "base16";
        "$selected" = p "base16";
        "$disabled" = p "base04";
      };
      feedback = {
        error = {
          base = p "base12";
          muted = p "base08";
        };
        warning = {
          base = p "base13";
          muted = p "base0A";
        };
        success = {
          base = p "base14";
          muted = p "base0B";
        };
        info = {
          base = p "base16";
          muted = p "base0D";
        };
      };
    };

    background = {
      base = p "base00";
      selection = p "base02";
      raised = {
        base = p "base01";
        high = p "base02";
        max = p "base03";
      };
      action = {
        primary = {
          base = "transparent";
          "$hovered" = p "base02";
          "$focused" = p "base16";
          "$pressed" = p "base02";
          "$selected" = "transparent";
          "$disabled" = p "base01";
        };
        secondary = {
          base = "transparent";
          "$hovered" = p "base01";
          "$focused" = p "base15";
        };
        destructive = {
          base = p "base08";
          "$hovered" = p "base12";
          "$focused" = p "base12";
        };
      };
      formfield = {
        base = p "base00";
      };
      feedback = {
        error = {
          base = mix palette.base00 palette.base08 0.25;
        };
        warning = {
          base = mix palette.base00 palette.base0A 0.25;
        };
        success = {
          base = mix palette.base00 palette.base0B 0.25;
        };
        info = {
          base = mix palette.base00 palette.base0D 0.25;
        };
      };
    };

    border = {
      base = p "base03";
    };

    scrollbar = {
      base = p "base02";
    };

    diff = {
      text = {
        added = p "base14";
        removed = p "base12";
        context = p "base04";
        hunkHeader = p "base16";
      };
      background = {
        added = mix palette.base00 palette.base0B 0.18;
        removed = mix palette.base00 palette.base08 0.18;
        context = p "base01";
      };
      highlight = {
        added = p "base0B";
        removed = p "base08";
      };
      lineNumber = {
        text = p "base04";
        background = {
          added = mix palette.base00 palette.base0B 0.30;
          removed = mix palette.base00 palette.base08 0.30;
        };
      };
    };

    find = {
      text = {
        current = p "base00";
      };
      background = {
        match = mix palette.base00 palette.base0A 0.35;
        current = p "base09";
      };
    };

    syntax = {
      comment = p "base04";
      keyword = p "base0E";
      function = p "base0D";
      variable = p "base08";
      string = p "base0B";
      number = p "base09";
      type = p "base0A";
      operator = p "base0C";
      punctuation = p "base05";
    };

    markdown = {
      text = p "base05";
      heading = p "base0E";
      link = p "base0D";
      linkText = p "base0C";
      code = p "base0B";
      blockQuote = p "base0A";
      emphasis = p "base0A";
      strong = p "base09";
      horizontalRule = p "base04";
      listItem = p "base0D";
      listEnumeration = p "base0C";
      image = p "base0D";
      imageText = p "base0C";
      codeBlock = p "base05";
    };
  };

  dark.hue = {
    gray = neutral;
    red = scale palette.base12;
    orange = scale palette.base09;
    yellow = scale palette.base13;
    green = scale palette.base14;
    cyan = scale palette.base15;
    blue = scale palette.base16;
    purple = scale palette.base17;
    accent = "$hue.cyan";
    interactive = "$hue.blue";
    neutral = "$hue.gray";
  };
}
