pragma Singleton
import QtQuick
import Quickshell

import qs.services
import qs.modules.contextmenu

Singleton {
  id: root

  property bool active: false
  readonly property var screen: Screens.currentScreen
  property point anchor: Qt.point(0, 0)
  property ContextMenuEntry content: null
  property bool closePending: false
 
  function open(menuEntry: ContextMenuEntry, x: real, y: real) {
    if (menuEntry === null) return;

    closePending = false;
    anchor = Qt.point(x, y);
    content = menuEntry;
    active = true;
  } 

  function close() {
    closePending = false;
    active = false;
  }

  function closeSoon() {
    closePending = true;
    Qt.callLater(() => { if (closePending) close(); });
  }

  function calculateTruePos(x: real, width: real, screenWidth: real): real {
    const minX = 0;
    const maxX = screenWidth - width;

    return Math.max(minX, Math.min(x, maxX));
  }
}