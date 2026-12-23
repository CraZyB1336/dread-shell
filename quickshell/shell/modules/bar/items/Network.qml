import QtQuick

import qs.services

ItemWrapper {
  id: root
  popout: "network"

  Image {
    id: icon
    source: Network.getNetworkIcon(Network.connectedWifiStrength)
    sourceSize.height: 16
    fillMode: Image.PreserveAspectFit
    mipmap: true
  }
}