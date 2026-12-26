import QtQuick
import Quickshell
import Quickshell.Widgets

import qs.components.containers
import qs.modules.bar.items
import qs.modules.bar.state

Item {
  id: root

  required property PopoutState popoutState
  readonly property ContentContainer container: background

  ContentContainer {
    id: background
    anchors.fill: parent

    Row {
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter

      spacing: 16 // TODO CHANGE TO CONFIG

      IconImage {
        id: icon
        source: Quickshell.iconPath("logo_small")
        implicitSize: 28 // TODO Change to config
        backer.smooth: true
        mipmap: true
      }

      Workspaces {
        id: workspaces
        anchors.verticalCenter: parent.verticalCenter
      }
    }

    AppName {
      anchors.centerIn: parent
    }

    Row {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      spacing: 12

      Clock { onClicked: root.popoutState.setPopout(popout) }

      Audio { onClicked: root.popoutState.setPopout(popout) }

      AppLibrary { onClicked: root.popoutState.setPopout(popout) }

      Network { onClicked: root.popoutState.setPopout(popout) }

      Battery { onClicked: root.popoutState.setPopout(popout) }

      Power { onClicked: root.popoutState.setPopout(popout) }
    }
  }
}