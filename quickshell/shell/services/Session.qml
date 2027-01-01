pragma Singleton

import Quickshell

Singleton {
  id: root

  property string pending: ""
  property bool pendingActive: false

  readonly property var actions: ({
    lock: { confirm: false, command: [""] },
    logout: { confirm: true, command: ["hyprctl", "dispatch", "exit"] },
    reboot: { confirm: true, command: ["systemctl", "reboot"] },
    poweroff: { confirm: true, command: ["systemctl", "poweroff"] },
  })

  function request(name: string) {
    if (pendingActive && actions[name].confirm) pending = name;
    else run(name);
  }

  function run(name: string) {
    Quickshell.execDetached(actions[name].command);
  }

  function cancel() {
    pending = "";
  }

  function confirm() {
    const name = pending;
    pending = "";
    if (name) run(name);
  }
}