import QtQuick

Rectangle {
  id: root

  property real percentage: 1

  implicitHeight: 32
  implicitWidth: implicitHeight * 0.75
  color: "transparent"
  border.width: 1
  border.color: "#ffffff"

  Item {
    anchors.centerIn: parent
    implicitHeight: root.implicitHeight - 6
    implicitWidth: root.implicitWidth - 6

    Rectangle {
      anchors.bottom: parent.bottom
      implicitHeight: parent.implicitHeight * root.percentage
      implicitWidth: parent.implicitWidth
    }
  }

  Rectangle {
    anchors.bottom: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
    implicitWidth: parent.implicitWidth * 0.5
    implicitHeight: 2
  }
}