import QtQuick
import Quickshell.Widgets

import qs.services

ItemWrapper {
  id: root
  popout: "network"

  IconImage {
    id: icon
    source: Network.getNetworkIcon(Network.strength)
    implicitHeight: 16
    implicitWidth: 24
    mipmap: true
  }
}