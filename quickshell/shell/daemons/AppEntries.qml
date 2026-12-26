pragma Singleton
import QtQuick
import Quickshell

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
    desktopApps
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
}