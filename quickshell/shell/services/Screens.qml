pragma Singleton

import Quickshell

Singleton {
  id: root

  readonly property list<ShellScreen> screens: Quickshell.screens; // Change later to valid screens based on config or settings
}