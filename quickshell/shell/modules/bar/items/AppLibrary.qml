import QtQuick
import Quickshell

import qs.components
import qs.config

ItemWrapper {
  id: root
  popout: "applibrary"

  StyledIcon {
    id: icon
    source: Quickshell.iconPath("library")
    size: Tokens.layout.iconBase
  }
}