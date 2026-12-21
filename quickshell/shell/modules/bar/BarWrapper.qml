pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.modules.bar.state

Item {
  id: root

  required property int barHeight
  readonly property int exclusiveZone: root.barHeight
  readonly property Bar bar: content.item as Bar
  readonly property Region blurRegion: bar?.container.blurRegion ?? null

  required property PopoutState popoutState

  implicitHeight: bar.implicitHeight

  Loader {
    id: content
    active: true

    anchors.top: parent.top
    anchors.right: parent.right
    anchors.left: parent.left

    sourceComponent: Bar {
      implicitHeight: root.barHeight
      popoutState: root.popoutState
    }
  }
}