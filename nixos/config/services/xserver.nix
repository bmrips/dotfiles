{
  config,
  lib,
  user,
  ...
}:

{
  services.xserver.xkb =
    let
      plasmaKeyboard = config.home-manager.users.${user}.programs.plasma.input.keyboard;
      joinAttr = name: lib.concatStringsSep "," (map (x: x.${name} or "") plasmaKeyboard.layouts);
    in
    {
      layout = joinAttr "layout";
      variant = joinAttr "variant";
      options = lib.concatStringsSep "," plasmaKeyboard.options;
    };
}
