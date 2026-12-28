import QtQuick
import Quickshell

import qs.services

Variants {
  id: root
  
  model: Screens.screens

  Scope {
    id: scope
    required property ShellScreen modelData

    Exclusions {
      screen: scope.modelData
      bar: content.bar
    }

    ContentDrawer {
      id: content
      modelData: scope.modelData
    }
  }
}