{ lib
, writeShellApplication
, symlinkJoin
, quickshell
, hyprlandPackage
, greeterPath
, hyprlandConfig
, sessionCommand
}:
let
  # The login screen itself. No argument -> greetd mode, --lock -> PAM mode.
  login = writeShellApplication {
    name = "dread-login";
    runtimeInputs = [ quickshell ];
    text = ''
      mode="login"
      if [ "''${1-}" = "--lock" ]; then
        mode="lock"
      fi

      export DREAD_LOGIN_MODE="$mode"
      export DREAD_LOGIN_SESSION=${lib.escapeShellArg sessionCommand}

      exec qs --no-duplicate -p ${lib.escapeShellArg greeterPath}
    '';
  };

  # What greetd runs: a bare Hyprland that does nothing but back the greeter.
  # `login` is on PATH here so hypr/greeter.lua can exec `dread-login`.
  session = writeShellApplication {
    name = "dread-login-session";
    runtimeInputs = [ hyprlandPackage login ];
    text = ''
      exec Hyprland --config ${lib.escapeShellArg hyprlandConfig}
    '';
  };
in
symlinkJoin {
  name = "dread-login";
  paths = [ login session ];
  meta.mainProgram = "dread-login";
}
