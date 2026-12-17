pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import qs.components.containers
import qs.modules.bar

BlankWindow {
  id: root
  name: "content-drawers"

  readonly property alias bar: barWrapper
  readonly property list<Region> blurRegions: [barWrapper.blurRegion].filter(r => r !== null)
  readonly property real innerWidth: root.width - 16 // todo change to config
  readonly property real innerHeight: root.height - 16 // todo change to config

  WlrLayershell.exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay

  anchors {
    top: true
    right: true
    bottom: true
    left: true
  }

  
  BackgroundEffect.blurRegion: Region {
    regions: root.blurRegions
  }
  mask: Region {}

  BarWrapper {
    id: barWrapper
    
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    // anchors.topMargin: 8
    // anchors.horizontalCenter: parent.horizontalCenter
    implicitHeight: root.innerHeight
    implicitWidth: root.innerWidth
  }
}