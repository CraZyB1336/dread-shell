pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Item {
  id: root

  readonly property int barHeight: 42
  readonly property int exclusiveZone: root.barHeight
  readonly property Bar bar: content.item as Bar
  readonly property Region blurRegion: bar?.container.blurRegion ?? null

  Loader {
    id: content
    active: true

    anchors.top: parent.top
    anchors.right: parent.right
    anchors.left: parent.left

    sourceComponent: Bar {
      implicitHeight: root.barHeight
    }
  }
}