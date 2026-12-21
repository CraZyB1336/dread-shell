pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.modules.bar.state

Item {
  id: root

  required property int barHeight
  readonly property Popout popout: content.item as Popout
  readonly property Region blurRegion: popout?.container.blurRegion ?? null
  required property PopoutState popoutState

  property bool popoutVisible: popoutState.popoutActive

  anchors.topMargin: root.barHeight
  implicitWidth: popoutVisible ? popout.implicitWidth : 0
  implicitHeight: popoutVisible ? popout.implicitHeight : 0

  Loader {
    id: content
    active: root.popoutVisible

    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter

    sourceComponent: Popout {
      popoutState: root.popoutState
    }
  }
}