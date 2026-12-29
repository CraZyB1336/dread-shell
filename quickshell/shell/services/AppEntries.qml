pragma Singleton
import QtQuick
import Quickshell
import Dread.Fuzzy

import qs.config

Singleton {
  id: root

  readonly property list<string> terminal: ["kitty"]

  readonly property var systemTray: ({
    title: "SYSTEM TRAY",
    items: [
      { text: "Power", icon: "power", action: ({ popout }) => popout.setPopout("power") },
      { text: "Battery", icon: "battery_cell", action: ({ popout }) => popout.setPopout("battery") },
      { text: "Wi-Fi", icon: "wifi_twothird", action: ({ popout }) => popout.setPopout("network") },
      { text: "Audio", icon: "volume_third", action: ({ popout }) => popout.setPopout("audio") },
    ],
  })

  readonly property var widgets: ({
    title: "WIDGETS",
    items: [
      { text: "File Explorer", icon: "folder", action: ({ popout }) => popout.setPopout("fileexplorer") },
    ]
  })

  readonly property var desktopApps: ({
    title: "DESKTOP APPLICATIONS",
    items: [...DesktopEntries.applications.values]
            .sort((a, b) => a.name.toLowerCase().localeCompare(b.name.toLowerCase()))
            .map(app => ({
              text: app.name,
              icon: Quickshell.iconPath(app.icon, true) !== "" ? app.icon : "application-x-executable",
              action: ({ popout }) => {
                root.launch(app);
                popout.closePopout();
              }
            }))
  })

  readonly property var allItems: [
    systemTray,
    widgets,
    desktopApps
  ]

  readonly property var conjoinedItems: [
    ...systemTray.items,
    ...desktopApps.items,
    ...widgets.items,
  ]

  function launch(app) {
    if (app.runInTerminal) {
      Quickshell.execDetached({
        command: [...root.terminal, ...app.command],
        workingDirectory: app.workingDirectory,
      });
    } else {
      app.execute();
    }
  }

  Timer {
    id: debounce
    interval: Tokens.animation.debounce
    repeat: false
    onTriggered: {
      const indices = Fuzzy.rank(root.query, root.conjoinedItems.map(a => a.text), root.limit);
      const result = [];

      for (const index of indices) {
        result.push(root.conjoinedItems[index]);
      }

      root.queryResultItems = result;
    }
  }

  property var queryResultItems
  property string query
  property int limit: 8

  function queryItems(query: string) {
    root.query = query;
    debounce.restart();
  }

  function setLimit(limit: int) {
    root.limit = limit;
  }
}