import QtQuick
import Quickshell
import Quickshell.Widgets

ItemWrapper {
  id: root
  popout: "applibrary"

  IconImage {
    id: icon
    source: Quickshell.iconPath("library")
    implicitSize: 16
    smooth: true
    mipmap: true
  }
}