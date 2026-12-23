pragma Singleton

import Quickshell
import Quickshell.Networking

Singleton {
  id: root

  readonly property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
  readonly property var wiredDevice: Networking.devices.values.find(d => d.type === DeviceType.Wired) ?? null

  readonly property var connectedDevice: {
    if (wiredDevice && wiredDevice.connected) return wiredDevice;
    else if (wifiDevice && wifiDevice.connected) return wifiDevice;
    else return null;
  }

  // Wifi
  readonly property list<WifiNetwork> wifiNetworks: wifiDevice?.networks.values ?? []
  readonly property WifiNetwork connectedWifiNetwork: wifiNetworks.find(n => n.connected) ?? null
  readonly property var foundWifiNetworks: wifiNetworks.filter(n => !n.connected).sort((a, b) => b.signalStrength - a.signalStrength)

  function scannerOn() {
    wifiDevice.scannerEnabled = true;
  }

  function scannerOff() {
    wifiDevice.scannerEnabled = false;
  }

  // Wired
  readonly property Network connectedWiredNetwork: wiredDevice?.network ?? null

  // TODO change to icon library or whatever it is called
  readonly property list<string> wifiIcons: [
    "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_empty.svg",
    "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_third.svg",
    "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_twothird.svg",
    "file://home/crazyb/Projects/dread-shell/assets/icons/wifi/wifi_full.svg"
  ]
  function getNetworkIcon(strength: real, wifi = true): string {
    return wifiIcons[Math.min(root.wifiIcons.length - 1, Math.floor(Math.max(0, strength) * root.wifiIcons.length))];
  }

  function getNetworkState(state: int): string {
    switch (state) {
      case ConnectionState.Disconnected: return "Connect";
      case ConnectionState.Unknown: return "Unknown";
      case ConnectionState.Connecting: return "Connecting";
      case ConnectionState.Connected: return "Disconnect";
      default: return "";
    }
  }

  function isWifiOpen(net: var): bool {
    return [WifiSecurityType.Open, WifiSecurityType.Owe].includes(net?.security);
  }

  function isWifiPsk(net: var): bool {
    return [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(net?.security);
  }
}