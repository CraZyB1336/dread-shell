pragma Singleton

import Quickshell
import Quickshell.Networking

Singleton {
  id: root

  readonly property NetworkDevice connectedDevice: Networking.devices.values.find(d => d.connected) ?? null
  readonly property bool connected: root.connectedDevice !== null
  // qmllint disable unresolved-type
  readonly property int type: root.connectedDevice?.type ?? DeviceType.None
  // qmllint enable unresolved-type
  readonly property bool isWifi: root.type === DeviceType.Wifi
  readonly property bool isWired: root.type === DeviceType.Wired
  readonly property string ssid: root.network?.name ?? ""
  readonly property real strength: root.network?.signalStrength ?? 0

  readonly property var network: root.isWifi ? (root.connectedDevice?.networks?.values.find(n => n.connected) ?? null) : null

  // TODO change to icon library or whatever it is called
  readonly property list<string> wifiIcons: [
    "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_empty.svg",
    "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_third.svg",
    "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_twothird.svg",
    "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_full.svg"
  ]
  function getNetworkIcon(strength: real, wifi = true) {
    // TODO add wired icon
    return wifiIcons[Math.min(root.wifiIcons.length - 1, Math.floor(Math.max(0, strength) * root.wifiIcons.length))];
  }
}