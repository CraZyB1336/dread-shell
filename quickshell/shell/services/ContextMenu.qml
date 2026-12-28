pragma Singleton
import QtQuick
import Quickshell

import qs.services

Singleton {
  id: root

  property bool active: false
  readonly property var screen: Screens.currentScreen
  property point anchor: Qt.point(0, 0)
  property Component content: null

// itemComponent: Component, 
  function open(x: real, y: real) {
    // if (itemComponent === null) return;
    anchor = Qt.point(x, y);
    // content = itemComponent;
    active = true;
  } 

  function close() {
    active = false;
    content = null;
  }

  function calculateTruePos(x: real, width: real, screenWidth: real): real {
    const minX = 0;
    const maxX = screenWidth - width;

    return Math.max(minX, Math.min(x, maxX));
  }
}