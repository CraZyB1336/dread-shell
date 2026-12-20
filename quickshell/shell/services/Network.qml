pragma Singleton

import Quickshell
import Quickshell.Networking

Singleton {
  id: root

  readonly property NetworkDevice connectedDevice: Networking.devices.values.find(d => d.connected) ?? null
  readonly property bool connected: root.connectedDevice !== null
  readonly property int type: root.connectedDevice?.type ?? DeviceType.None
  readonly property bool isWifi: root.type === DeviceType.Wifi
  readonly property bool isWired: root.type === DeviceType.Wired

  
}