//@ pragma IconTheme Dread
import QtQuick
import Quickshell

import qs.modules.drawers
import qs.config
import qs.daemons

ShellRoot {
  id: root

  // Instantiate these singletons on shell init
  Component.onCompleted: {
    Tokens;
    Shortcuts;
    AppEntries;
  }

  Background {}
  MainDrawer {}
}