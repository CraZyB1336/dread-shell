pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import qs.components.containers
import qs.modules.bar.popouts
import qs.modules.bar.state
import qs.modules.bar
import qs.daemons

BlankWindow {
  id: root
  name: "content-drawers"

  readonly property alias bar: barWrapper
  readonly property int barHeight: 42
  readonly property list<Region> blurRegions: [barWrapper, popouts]
    .filter(w => w.visible)
    .map(w => w.blurRegion)
    .filter(r => r !== null)

  WlrLayershell.exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.keyboardFocus: popoutStateMngr.popoutActive ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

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
  }

  HyprlandFocusGrab {
    windows: [root]
    active: popoutStateMngr.popoutActive
    onCleared: popoutStateMngr.closePopout()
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

  BarWrapper {
    id: barWrapper
    
    barHeight: root.barHeight
    popoutState: popoutStateMngr

    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
  }


  PopoutsWrapper {
    id: popouts
    popoutState: popoutStateMngr

    anchors.top: parent.top
    anchors.topMargin: root.barHeight
    anchors.horizontalCenter: parent.horizontalCenter
  }
}