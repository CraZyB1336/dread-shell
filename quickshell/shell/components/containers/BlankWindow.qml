import QtQuick
import Quickshell
import Quickshell.Wayland

// qmllint disable uncreatable-type
PanelWindow {
// qmllint enable uncreatable-type
  id: root

  required property string name

  WlrLayershell.namespace: `dread-${name}`
  color: "transparent"
}