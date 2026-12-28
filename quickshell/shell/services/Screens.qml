pragma Singleton

import Quickshell
import Quickshell.Hyprland

Singleton {
  id: root

  readonly property list<ShellScreen> screens: Quickshell.screens; // Change later to valid screens based on config or settings
  readonly property HyprlandMonitor currentScreen: Hyprland.focusedMonitor
}