pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  readonly property DPalette palette: DPalette {}
  readonly property DLayout layout: DLayout {}
  readonly property DAnim animation: DAnim {}
}