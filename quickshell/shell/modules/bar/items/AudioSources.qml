import QtQuick
import Quickshell

import qs.services

ItemWrapper {
  id: root
  popout: "audio"

  Image {
    id: icon
    source: Quickshell.iconPath("volume_twothird")
    height: 16
    fillMode: Image.PreserveAspectFit
    mipmap: true
  }
}