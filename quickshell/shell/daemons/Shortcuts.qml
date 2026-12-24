pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
  id: root

  signal appLibraryOpen()

  // qmllint disable unresolved-type
  CustomShortcut {
  // qmllint enable unresolved-type
    name: "app-library"
    onPressed: root.appLibraryOpen()
  }

  // qmllint disable unresolved-type
  component CustomShortcut: GlobalShortcut { appid: "dread" }
  // qmllint enable unresolved-type
}