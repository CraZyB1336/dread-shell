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
      # Everything after `--` goes to Hyprland. Without the separator
      # start-hyprland silently swallows `--config`, Hyprland falls back to
      # $HOME/.config/hypr for the greeter user (/var/empty), fails to generate
      # a default config there and exits -> greetd restart loop.
      exec start-hyprland -- --config ${lib.escapeShellArg hyprlandConfig}
    '';
  };
in
symlinkJoin {
  name = "dread-login";
  paths = [ login session ];
  meta.mainProgram = "dread-login";
}
