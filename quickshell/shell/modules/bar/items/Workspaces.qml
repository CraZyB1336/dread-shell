pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

Row {
  id: root

  readonly property int focusedId: Hyprland.focusedWorkspace?.id ?? -1

  spacing: 4

  Repeater {
    model: 10

    Workspace {
      isSelected: workspaceId === root.focusedId
    }
  }
}