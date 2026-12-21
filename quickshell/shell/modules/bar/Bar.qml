import QtQuick
import Quickshell.Widgets

import qs.components.containers
import qs.modules.bar.items

Item {
  id: root

  readonly property ContentContainer container: background

  ContentContainer {
    id: background
    anchors.fill: parent
    border.width: 0
    
    // Rectangle {
    //   implicitHeight: 1
    //   implicitWidth: background.width
    //   anchors.bottom: parent.bottom
    //   anchors.bottomMargin: -background.paddingY - 1
    //   x: -background.paddingX
    //   color: "#656565"
    // }

    Row {
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter

      spacing: 16 // TODO CHANGE TO CONFIG

      IconImage {
        id: icon
        source: "file://home/crazyb/Projects/dread-shell/assets/icons/logo_small.svg"
        implicitSize: 28 // TODO Change to config
        backer.smooth: false
      }

      Workspaces {
        anchors.verticalCenter: parent.verticalCenter
      }
    }

    Row {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      spacing: 12

      Clock {}

      Network {}

      Battery {}

      Power {}
    }
  }
}