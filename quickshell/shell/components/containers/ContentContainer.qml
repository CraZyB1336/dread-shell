pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Rectangle {
  id: root

  color: "#cc000000"

  property color borderColor: '#a9a9a9' // TODO change to config
  property int borderInsetX: 8
  property int borderInsetY: 6
  property int padding: 4
  property int decorSize: 4
  property int decorMargin: -1

  readonly property Region blurRegion: Region {
    item: root
    radius: root.radius
  }

  default property alias content: contentArea.data
  readonly property alias contentItem: contentArea

  Rectangle {
    id: borderWrapper
    anchors.fill: parent
    anchors.leftMargin: root.borderInsetX
    anchors.rightMargin: root.borderInsetX
    anchors.topMargin: root.borderInsetY
    anchors.bottomMargin: root.borderInsetY

    color: "transparent"
    border.width: 1
    border.color: root.borderColor

    Repeater {
      model: 4

      Rectangle {
        required property int index
        readonly property bool isRight: index % 2 === 1
        readonly property bool isBottom: index >= 2

        width: root.decorSize
        height: root.decorSize
        x: isRight ? borderWrapper.width - width - root.decorMargin : root.decorMargin
        y: isBottom ? borderWrapper.height - height - root.decorMargin : root.decorMargin

        rotation: 45
        antialiasing: true
        color: root.borderColor
      }
    }

    Item {
      id: contentArea
      anchors.fill: parent
      anchors.margins: borderWrapper.border.width + root.padding
    }
  }
}