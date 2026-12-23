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
    implicitHeight: root.implicitHeight
    implicitWidth: root.implicitWidth

    Image {
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      sourceSize.height: parent.implicitHeight
      fillMode: Image.PreserveAspectFit
      source: "file://home/crazyb/Projects/dread-shell/assets/icons/battery_percentage.svg"
    }
  }
}