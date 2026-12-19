pragma ComponentBehavior: Bound

import QtQuick

// Animations and stuff should be handled here. No visuals
Item {
  id: root

  anchors.verticalCenter: parent.verticalCenter

  default property Component content
  property bool asynchronous: false

  readonly property Item item: loader.item as Item

  implicitWidth: loader.implicitWidth
  implicitHeight: loader.implicitHeight

  Loader {
    id: loader

    anchors.centerIn: parent

    active: true
    asynchronous: root.asynchronous
    sourceComponent: root.content
  }
}