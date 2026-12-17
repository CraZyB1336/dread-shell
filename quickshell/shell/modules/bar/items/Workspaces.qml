pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

Row {
  id: root

  readonly property int focusedId: Hyprland.focusedWorkspace?.id ?? -1
  readonly property var workspaceDataById: {
    const map = {};
    for (const workspace of Hyprland.workspaces.values) map[workspace.id] = workspace;
    return map;
  }

  spacing: 4

  Repeater {
    model: 10

    Workspace {
      id: workspace
      isSelected: workspaceId === root.focusedId
      distance: 1.0 - (Math.abs(root.focusedId - workspaceId) / (10))
      iconPaths: {
        void DesktopEntries.applications;

        const seen = [];
        const paths = [];

        for (const topLevel of (root.workspaceDataById[workspace.workspaceId]?.toplevels.values ?? [])) {
          const appId = topLevel.wayland?.appId ?? topLevel.lastIpcObject?.class ?? "";
          if (appId === "") continue;
          const entry = DesktopEntries.heuristicLookup(appId);
          const id = entry?.id ?? appId;
          if (seen.includes(id)) continue;

          seen.push(id);
          paths.push(Quickshell.iconPath(entry?.icon ?? appId.toLowerCase(), "application-x-executable"));
        }

        return paths;
      }
    }
  }
}