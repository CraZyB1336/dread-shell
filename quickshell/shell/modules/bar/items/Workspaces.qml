pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland

Row {
  id: root

  readonly property int focusedId: Hyprland.focusedWorkspace?.id ?? -1
  readonly property var workspaceDataById: {
    const map = {};
    for (const workspace of Hyprland.workspaces.values) map[workspace.id] = workspace;
    return map;
  }

  spacing: 12

  Repeater {
    model: 10

    Workspace {
      id: workspace
      isSelected: workspaceId === root.focusedId
      distance: 1.0 - (Math.abs(root.focusedId - workspaceId) / (10))
      hasApps: root.workspaceDataById[workspace.workspaceId]?.toplevels?.values.length > 0
    }
  }
}