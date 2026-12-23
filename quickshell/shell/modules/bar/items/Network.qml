import QtQuick

import qs.services

ItemWrapper {
  id: root
  popout: "network"

  Image {
    id: icon
    source: Network.getNetworkIcon(Network.connectedWifiNetwork?.signalStrength ?? 0.0)
    sourceSize.height: 16
    fillMode: Image.PreserveAspectFit
    mipmap: true
  }
}