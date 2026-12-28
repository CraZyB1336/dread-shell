import QtQuick
import Quickshell

import qs.components

ItemWrapper {
  id: root
  popout: "power"

  StyledIcon {
    id: icon
    source: Quickshell.iconPath("power")
    size: 16
  }
}