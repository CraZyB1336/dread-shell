{ lib, writeShellApplication, quickshell, qt6, dread-plugin, shellPath }:
writeShellApplication {
  name = "dread-shell";
  runtimeInputs = [ quickshell ];
  text = ''
    export QML_IMPORT_PATH="${dread-plugin}/${qt6.qtbase.qtQmlPrefix}''${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"

    if [ "$#" -eq 0 ]; then
      exec qs --no-duplicate -p ${lib.escapeShellArg shellPath}
    fi
    exec qs -p ${lib.escapeShellArg shellPath} "$@"
  '';
}
