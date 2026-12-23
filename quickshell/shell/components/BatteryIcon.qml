import QtQuick

Item {
  id: root
  property real iconHeight: 48
  readonly property real iconWidth: iconHeight * 0.75
  property bool isSquareIcon: false
  property real percentage: 1

  implicitHeight: iconHeight
  implicitWidth: isSquareIcon ? iconHeight : iconWidth

  Image {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    width: root.iconHeight
    fillMode: Image.PreserveAspectFit
    source: "file://home/crazyb/Projects/dread-shell/assets/icons/battery_cell.svg"
  }

  Item {
    anchors.bottom: parent.bottom
    implicitHeight: root.implicitHeight * percentage
    implicitWidth: root.implicitWidth

    clip: true

    Image {
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      sourceSize.height: root.implicitHeight
      fillMode: Image.PreserveAspectFit
      source: "file://home/crazyb/Projects/dread-shell/assets/icons/battery_percentage.svg"
    }
  }
}