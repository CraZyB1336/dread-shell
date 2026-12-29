import QtQuick
import Quickshell

import qs.components
import qs.config

ItemWrapper {
  id: root
  popout: "power"

  StyledIcon {
    id: icon
    source: Quickshell.iconPath("power")
    size: Tokens.layout.iconBase
  }
}