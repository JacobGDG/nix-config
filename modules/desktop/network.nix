{
  flake.modules.homeManager.network = {
    lib,
    pkgs,
    ...
  }: let
    # newt colour names are ANSI slots, which kitty maps onto the palette
    newtColors = lib.concatStringsSep ";" (lib.mapAttrsToList (k: v: "${k}=${v}") {
      root = ",default";
      roottext = "gray,default";
      helpline = "gray,default";
      shadow = "default,default";
      border = "lightgray,black";
      window = "lightgray,black";
      title = "yellow,black";
      label = "lightgray,black";
      textbox = "lightgray,black";
      acttextbox = "black,yellow";
      button = "lightgray,gray";
      actbutton = "black,yellow";
      compactbutton = "lightgray,black";
      checkbox = "lightgray,black";
      actcheckbox = "black,yellow";
      entry = "white,gray";
      disentry = "gray,black";
      listbox = "lightgray,black";
      actlistbox = "lightgray,black";
      sellistbox = "yellow,black";
      actsellistbox = "black,yellow";
      emptyscale = ",gray";
      fullscale = ",yellow";
    });
  in {
    home.packages = [
      (pkgs.writeShellScriptBin "nm-menu" ''
        export NEWT_COLORS='${newtColors}'
        exec uwsm-app -- kitty --class nmtui --title "Network" nmtui connect
      '')
    ];
  };
}
