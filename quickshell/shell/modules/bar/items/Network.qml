import QtQuick
import Quickshell

import qs.services

ItemWrapper {
  id: root
  popout: "network"

  Image {
    id: icon
    source: Network.connectedDevice 
            ? Network.getNetworkIcon(Network.connectedWifiNetwork?.signalStrength ?? 0.0)
            : Quickshell.iconPath("wifi_none")
    height: 16
    fillMode: Image.PreserveAspectFit
    smooth: true
    mipmap: true
  }
}