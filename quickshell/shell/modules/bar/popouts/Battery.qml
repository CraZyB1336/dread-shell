import QtQuick
import Quickshell.Services.UPower

import qs.components
import qs.config

FocusScope {
  id: root

  implicitHeight: row.implicitHeight
  implicitWidth: row.implicitWidth

  Row {
    id: row
    anchors.centerIn: parent

    spacing: Tokens.layout.spacingBase

    BatteryIcon {
      anchors.verticalCenter: parent.verticalCenter
      iconHeight: Tokens.layout.iconXL
      percentage: UPower.displayDevice.percentage
    }

    StyledText {
      anchors.verticalCenter: parent.verticalCenter
      text: `${(UPower.displayDevice.percentage * 100).toFixed(0)}%`
      font.pixelSize: Tokens.layout.fontLG
    }
  }
}