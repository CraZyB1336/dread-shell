//@ pragma IconTheme Dread
import QtQuick
import Quickshell

import qs.modules.drawers
import qs.config

ShellRoot {
  id: root

  // Instantiate these singletons on shell init
  Component.onCompleted: {
    Tokens;
  }

  Background {}
  MainDrawer {}
}