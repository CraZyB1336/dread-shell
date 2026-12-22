pragma Singleton

import Quickshell

Singleton {
  id: root

  property string pending: ""

  readonly property var actions: ({
    lock: { confirm: false, command: [""] },
    logout: { confirm: true, command: ["hyprshutdown"] },
    reboot: { confirm: true, command: ["systemctl", "reboot"] },
    poweroff: { confirm: true, command: ["systemctl", "poweroff"] },
  })

  function request(name: string) {
    if (!Object.hasOwn(actions, name)) return;
    if (actions[name].confirm) pending = name;
    else run(name);
  }

  function run(name: string) {
    if (!Object.hasOwn(actions, name)) return;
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