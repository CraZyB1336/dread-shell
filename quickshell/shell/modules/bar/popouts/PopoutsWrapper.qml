pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Item {
  id: root

  required property int barHeight
  readonly property Popout popout: content.item as Popout
  readonly property Region blurRegion: popout?.container.blurRegion ?? null

  anchors.topMargin: root.barHeight

  Loader {
    id: content
    active: true

    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter

    sourceComponent: Popout {}
  }
}