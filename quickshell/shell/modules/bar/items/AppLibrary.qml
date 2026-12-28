import QtQuick
import Quickshell

import qs.components

ItemWrapper {
  id: root
  popout: "applibrary"

  StyledIcon {
    id: icon
    source: Quickshell.iconPath("library")
    size: 16
  }
}