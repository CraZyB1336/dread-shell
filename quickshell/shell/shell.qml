import QtQuick
import Quickshell

import qs.services
import qs.modules.bar

ShellRoot {
  id: root

  // Per-screen UI
  Variants {
    model: Screens.screens

    Bar {
      required property var modelData
      screen: modelData
    }
  }
}