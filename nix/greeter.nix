{ lib, writeShellApplication, symlinkJoin, quickshell, hyprlandPackage, greeterPath, hyprlandConfig }:
let
  login = writeShellApplication {
    name = "dread-login";
    runtimeInputs = [ quickshell ];
    text = ''
      exec qs --no-duplicate -p ${lib.escapeShellArg greeterPath}
    '';
  };

  session = writeShellApplication {
    name = "dread-login-session";
    runtimeInputs = [ hyprlandPackage login ];
    text = ''
      exec start-hyprland --config ${lib.escapeShellArg hyprlandConfig}
    '';
  };
in
symlinkJoin {
  name = "dread-login";
  paths = [ login session ];
  meta.mainProgram = "dread-login";
}
