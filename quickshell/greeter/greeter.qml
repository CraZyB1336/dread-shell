import QtQuick
import Quickshell
import Quickshell.Wayland

import qs

ShellRoot {
  id: root

  WlSessionLock {
    id: sessionLock
    locked: Auth.lock

    WlSessionLockSurface {
      id: sessionSurface
      color: '#000000'

      Background {}

      Content {}
    }
  }
}
