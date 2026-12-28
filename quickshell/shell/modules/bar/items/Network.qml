import QtQuick
import Quickshell

import qs.components
import qs.services

ItemWrapper {
  id: root
  popout: "network"

  StyledIcon {
    id: icon
    source: Network.connectedDevice 
            ? Network.getNetworkIcon(Network.connectedWifiNetwork?.signalStrength ?? 0.0)
            : Quickshell.iconPath("wifi_none")
    heightBased: true
  }
}