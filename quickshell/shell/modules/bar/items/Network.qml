import QtQuick

import qs.services

ItemWrapper {
  id: root
  popout: "network"

  Image {
    id: icon
    source: Network.connectedDevice 
            ? Network.getNetworkIcon(Network.connectedWifiNetwork?.signalStrength ?? 0.0)
            : "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_none.svg"
    sourceSize.height: 16
    fillMode: Image.PreserveAspectFit
    mipmap: true
  }
}