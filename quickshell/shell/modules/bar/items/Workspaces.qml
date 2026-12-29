pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland

import qs.config

Row {
  id: root

  readonly property int focusedId: Hyprland.focusedWorkspace?.id ?? -1
  readonly property var workspaceDataById: {
    const map = {};
    for (const workspace of Hyprland.workspaces.values) map[workspace.id] = workspace;
    return map;
  }

  spacing: Tokens.layout.spacingXS

  Repeater {
    model: Tokens.layout.workspaceAmount

    Workspace {
      id: workspace
      isSelected: workspaceId === root.focusedId
      distance: 1.0 - (Math.abs(root.focusedId - workspaceId) / (Tokens.layout.workspaceAmount))
      hasApps: root.workspaceDataById[workspace.workspaceId]?.toplevels?.values.length > 0
    }
  }
}