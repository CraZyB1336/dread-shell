pragma Singleton

import Quickshell
import Quickshell.Networking

Singleton {
  id: root

  // qmllint disable missing-property
  readonly property var connectedDevice: Networking.devices.values.find(d => d.connected) ?? null
  // qmllint enable missing-property

  readonly property bool isWifiDevice: connectedDevice ? connectedDevice.type === DeviceType.Wifi : false
  readonly property bool isWiredDevice: connectedDevice ? connectedDevice.type === DeviceType.Wired : false
  readonly property bool connected: connectedWifiNetwork || (connectedWiredNetwork?.connected ?? false)

  // Wifi
  readonly property list<WifiNetwork> wifiNetworks: isWifiDevice ? connectedDevice?.networks.values ?? [] : []
  readonly property WifiNetwork connectedWifiNetwork: wifiNetworks.find(n => n.connected) ?? null
  readonly property string connectedWifiName: connectedWifiNetwork?.name ?? ""
  readonly property real connectedWifiStrength: connectedWifiNetwork?.signalStrength ?? 0.0
  readonly property var foundWifiNetworks: wifiNetworks.filter(n => !n.connected).sort((a, b) => b.signalStrength - a.signalStrength)

  function scannerOn() {
    if (root.isWifiDevice) connectedDevice.scannerEnabled = true;
  }

  function scannerOff() {
    if (root.isWifiDevice) connectedDevice.scannerEnabled = false;
  }

  // Wired
  readonly property Network connectedWiredNetwork: isWiredDevice ? connectedDevice.network : null

  // TODO change to icon library or whatever it is called
  readonly property list<string> wifiIcons: [
    "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_empty.svg",
    "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_third.svg",
    "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_twothird.svg",
    "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_full.svg"
  ]
  function getNetworkIcon(strength: real, wifi = true) {
    return wifiIcons[Math.min(root.wifiIcons.length - 1, Math.floor(Math.max(0, strength) * root.wifiIcons.length))];
  }
}