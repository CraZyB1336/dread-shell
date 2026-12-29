import QtQuick
import Quickshell.Services.UPower

import qs.components
import qs.config

// TODO: add not laptop battery state, and isPowering state
ItemWrapper {
  id: root
  popout: "battery"

  BatteryIcon {
    iconHeight: Tokens.layout.iconBase
    percentage: UPower.displayDevice.percentage
  }
}