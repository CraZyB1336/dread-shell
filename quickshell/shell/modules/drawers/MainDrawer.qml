import QtQuick
import Quickshell

import qs.services

Variants {
  id: root
  
  model: Screens.screens

  Scope {
    id: scope
    required property var modelData

    Exclusions {
      screen: scope.modelData
      bar: content.bar
    }

    ContentDrawer {
      id: content
      screen: scope.modelData
    }
  }
}