import QtQuick
import Quickshell.Services.UPower

import qs.components

// TODO: add not laptop battery state, and isPowering state
ItemWrapper {
  id: root
  popout: "battery"

  BatteryIcon {
    iconHeight: 16
    percentage: UPower.displayDevice.percentage
  }
}