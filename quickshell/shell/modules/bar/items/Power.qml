import QtQuick
import Quickshell
import Quickshell.Widgets

ItemWrapper {
  id: root
  popout: "power"

  IconImage {
    id: icon
    source: Quickshell.iconPath("power")
    implicitSize: 16
    mipmap: true
  }
}