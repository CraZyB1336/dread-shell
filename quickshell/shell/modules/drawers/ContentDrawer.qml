pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import qs.components.containers
import qs.modules.bar.popouts
import qs.modules.bar

BlankWindow {
  id: root
  name: "content-drawers"

  readonly property alias bar: barWrapper
  readonly property list<Region> blurRegions: [barWrapper.blurRegion, popoutWrapper.blurRegion].filter(r => r !== null)
  readonly property real innerWidth: root.width - 16 // todo change to config
  readonly property real innerHeight: root.height - 16 // todo change to config

  WlrLayershell.exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Top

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
    implicitHeight: root.innerHeight
    implicitWidth: root.innerWidth
  }


  PopoutsWrapper {
    id: popoutWrapper
    barHeight: barWrapper.barHeight
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
  }
}