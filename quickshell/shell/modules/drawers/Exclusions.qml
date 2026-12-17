pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.modules.bar as Bar
import qs.components.containers

Scope {
  id: root

  required property ShellScreen screen
  required property Bar.BarWrapper bar

  ExclusionZone {
    anchors.top: true
    exclusiveZone: root.bar.exclusiveZone
  }

  ExclusionZone {
    anchors.right: true
  }

  ExclusionZone {
    anchors.bottom: true
  }

  ExclusionZone {
    anchors.left: true
  }

  component ExclusionZone: BlankWindow {
    screen: root.screen
    name: "border-exclusions"
    exclusiveZone: 0
    mask: Region {}
    implicitWidth: 1
    implicitHeight: 1
  }
}