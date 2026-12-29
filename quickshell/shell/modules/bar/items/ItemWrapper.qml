pragma ComponentBehavior: Bound

import QtQuick

Item {
  id: root

  default property Component content
  required property string popout
  readonly property Item item: loader.item as Item
  property bool asynchronous: false
  property bool interactable: true

  anchors.verticalCenter: parent.verticalCenter
  implicitWidth: loader.implicitWidth
  implicitHeight: loader.implicitHeight

  opacity: hover.hovered ? 0.5 : 1.0

  signal clicked()

  Loader {
    id: loader

    anchors.centerIn: parent

    active: true
    asynchronous: root.asynchronous
    sourceComponent: root.content
  }

  HoverHandler {
    id: hover
    enabled: loader.loaded && root.interactable
    cursorShape: Qt.PointingHandCursor
  }

  TapHandler {
    id: tap
    enabled: loader.loaded && root.interactable
    onTapped: root.clicked()
  }
}