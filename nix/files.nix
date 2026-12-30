{ lib, writeShellApplication, writeTextDir, symlinkJoin, coreutils, systemd, dbusActivation ? false, systemdUnit ? "dread-shell.service" }:
let
  portalBusName = "org.freedesktop.impl.portal.desktop.dread";

  # Opening folders through FileManager1, targets xdg-open and "show in folder" requests
  dread-open = writeShellApplication {
    name = "dread-open";
    runtimeInputs = [ coreutils systemd ];
    text = ''
      targets=()
      for arg in "$@"; do
        case "$arg" in
          *://*) targets+=("$arg") ;;
          *) targets+=("$(realpath -m -- "$arg")") ;;
        esac
      done
      if [ "''${#targets[@]}" -eq 0 ]; then
        targets=("$HOME")
      fi

      exec busctl --user call org.freedesktop.FileManager1 /org/freedesktop/FileManager1 org.freedesktop.FileManager1 ShowFolders ass "''${#targets[@]}" "''${targets[@]}" ""
    '';
  };

  # xdg-open needs a desktop application registered
  desktopFile = writeTextDir "share/applications/dread-file.desktop" ''
    [Desktop Entry]
    Type=Application
    Name=Dread Files
    GenericName=File Manager
    Icon=folder
    Exec=${lib.getExe dread-open} %U
    MimeType=inode/directory
    Categories=System;FileTools;FileManager;
    Terminal=false
    NoDisplay=true
  '';

  portalFile = writeTextDir "share/xdg-desktop-portal/portals/dread.portal" ''
    [portal]
    DBusName=${portalBusName}
    Interfaces=org.freedesktop.impl.portal.FileChooser;
  '';

  dbusService = name: writeTextDir "share/dbus-1/services/${name}.service" ''
    [D-BUS Service]
    Name=${name}
    Exec=${coreutils}/bin/false
    SystemdService=${systemdUnit}
  '';
in
symlinkJoin {
  name = "dread-files";
  paths = [ dread-open desktopFile portalFile ]
    ++ lib.optionals dbusActivation [
      (dbusService portalBusName)
      (dbusService "org.freedesktop.FileManager1")
    ];

  meta = {
    description = "Dread-Shell File Manager and File Picker";
    mainProgram = "dread-open";
    platforms = lib.platforms.linux;
  };
}