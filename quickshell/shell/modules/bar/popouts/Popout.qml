pragma ComponentBehavior: Bound

import QtQuick

import qs.components.containers
import qs.modules.bar.state

Item {
  id: root

  required property PopoutState popoutState
  readonly property ContentContainer container: background
  readonly property Content currentPopoutContent: background.contentItem.children.find(c => c.popoutActive) ?? null

  implicitHeight: background.implicitHeight
  implicitWidth: background.implicitWidth

  ContentContainer {
    id: background

    implicitHeight: root.currentPopoutContent ? root.currentPopoutContent.implicitHeight + paddingY * 2 : 0
    implicitWidth: root.currentPopoutContent ? root.currentPopoutContent.implicitWidth + paddingX * 2 : 0

    bottomRightRadius: 8
    bottomLeftRadius: 8

    Content {
      popoutName: "power"

      sourceComponent: Power {}
    }

  }

  component Content: Loader {
    id: content

    required property string popoutName
    readonly property bool popoutActive: root.popoutState.currentPopout === popoutName
    
    anchors.centerIn: parent
    active: popoutActive // for now the same, but later on animation change
  }
}