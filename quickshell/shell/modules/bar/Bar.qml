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

    Row {
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter

      spacing: 12 // TODO CHANGE TO CONFIG

      IconImage {
        id: icon
        source: "file://home/crazyb/Projects/dread-shell/assets/icons/logo_small.svg"
        implicitSize: 28
      }

      Workspaces {
        anchors.verticalCenter: parent.verticalCenter
      }
    }

    Row {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      spacing: 12

      Battery {}

      Clock {}
    }
  }
}