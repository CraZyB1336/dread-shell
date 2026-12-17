import QtQuick

Rectangle {
  id: root

  required property int index
  required property bool isSelected
  readonly property int workspaceId: index + 1


  implicitWidth: 24
  implicitHeight: 16

  color: isSelected ? '#ffffff' : "transparent"
  border.width: 1
  border.color: "#ffffff"
}