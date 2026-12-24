import QtQuick
import Quickshell.Services.UPower

import qs.components

FocusScope {
  id: root

  implicitHeight: row.implicitHeight
  implicitWidth: row.implicitWidth

  Row {
    id: row
    anchors.centerIn: parent

    spacing: 16 // CONFIG

    BatteryIcon {
      anchors.verticalCenter: parent.verticalCenter
      iconHeight: 24
      percentage: UPower.displayDevice.percentage
    }

    StyledText {
      anchors.verticalCenter: parent.verticalCenter
      text: `${(UPower.displayDevice.percentage * 100).toFixed(0)}%`
      font.pixelSize: 20
    }
  }
}