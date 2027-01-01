import QtQuick
import Quickshell

import qs.config

Item {
  id: root

  required property bool isScreen
  readonly property Region blurRegion: loader.loaded ? loader.item.blurRegion : null

  Loader {
    anchors.fill: parent

    sourceComponent: Rectangle {
      color: Tokens.palette.modalBackground
    }
  }

  Loader {
    id: loader
    active: root.isScreen
    anchors.centerIn: parent
    sourceComponent: DialogBox {}
  }
}