pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import qs.components.containers
import qs.modules.bar.popouts
import qs.modules.bar.state
import qs.modules.bar
import qs.modules.contextmenu
import qs.modules.modal
import qs.daemons
import qs.services
import qs.config

BlankWindow {
  id: root
  name: "content-drawers"

  required property var modelData
  readonly property alias bar: barWrapper
  readonly property list<Region> blurRegions: [barWrapper, popouts, context]
    .filter(w => w.visible)
    .map(w => w.blurRegion)
    .filter(r => r !== null)
  readonly property bool isCurrentScreen: Screens.currentScreen !== null && Screens.currentScreen.name === modelData.name
  readonly property bool contextActive: ContextMenu.active && isCurrentScreen

  screen: modelData

  WlrLayershell.exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.keyboardFocus: popoutStateMngr.popoutActive || contextActive 
                               ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

  anchors {
    top: true
    right: true
    bottom: true
    left: true
  }

  // qmllint disable  
  BackgroundEffect.blurRegion: Region {
    regions: root.blurRegions
  }
  // qmllint enable

  mask: Region {
    Region { item: barWrapper }
    Region { item: popouts }
    Region { item: context }
  }

  HyprlandFocusGrab {
    windows: [root]
    active: popoutStateMngr.popoutActive || root.contextActive
    onCleared: {
      popoutStateMngr.closePopout();
      ContextMenu.close();
    }
  }

  PopoutState {
    id: popoutStateMngr
    currentPopout: ""
    popoutActive: false
  }

  Connections {
    target: Shortcuts
    function onAppLibraryOpen() {
      if (Hyprland.monitorFor(root.screen) === Hyprland.focusedMonitor)
        popoutStateMngr.setPopout("applibrary");
    }
  }

  Connections {
    target: Files
    function onExplorerRequested() {
      console.log("something sdas")
      if (root.isCurrentScreen) popoutStateMngr.setPopout("fileexplorer");
    }
    function onPickerRequested() {
      if (root.isCurrentScreen) popoutStateMngr.setPopout("fileexplorer");
    }
    function onPickerFinished() {
      if (root.isCurrentScreen) popoutStateMngr.closePopout();
    }
  }

  BarWrapper {
    id: barWrapper
    
    barHeight: Tokens.layout.barHeight
    popoutState: popoutStateMngr

    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
  }


  PopoutsWrapper {
    id: popouts
    popoutState: popoutStateMngr

    anchors.top: parent.top
    anchors.topMargin: Tokens.layout.barHeight
    anchors.horizontalCenter: parent.horizontalCenter
  }

  MouseArea {
    anchors.fill: parent
    visible: root.contextActive
    enabled: root.contextActive
    acceptedButtons: Qt.AllButtons
    onPressed: (mouse) => {
      ContextMenu.close();
      mouse.accepted = false;
    }
  }

  ContextWrapper {
    id: context
    showContextMenu: root.contextActive
    onFocusChanged: {
      if (focus) return;
      ContextMenu.close()
      if (popouts.activePopout && !popouts.focus) popouts.focus = true;
    }
    Keys.onEscapePressed: ContextMenu.close()
    x: ContextMenu.calculateTruePos(ContextMenu.anchor.x, width, root.modelData.width)
    y: ContextMenu.calculateTruePos(ContextMenu.anchor.y, height, root.modelData.height)
  }

  DialogWrapper {
    id: dialog
    visible: Dialog.current !== null
    anchors.fill: parent
    isScreen: root.isCurrentScreen
  }
}