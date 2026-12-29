import QtQuick
import Quickshell
import Quickshell.Hyprland

import qs.components
import qs.config

Row {
  id: root

  readonly property list<HyprlandToplevel> toplevels: Hyprland.focusedWorkspace?.toplevels ? Hyprland.focusedWorkspace.toplevels.values : []
  readonly property string activeAppName: toplevels.find(t => t.activated)?.title ?? "DESKTOP"
  property string currentName: "DESKTOP"

  width: implicitWidth

  spacing: Tokens.layout.spacingXS

  onActiveAppNameChanged: changeAnim.restart()

  SequentialAnimation {
    id: changeAnim
    Anim {
      target: styledText
      property: "opacity"
      from: 1
      to: 0
      duration: Tokens.animation.faster
    }

    ScriptAction {
      script: root.currentName = root.activeAppName
    }

    Anim {
      target: styledText
      property: "opacity"
      from: 0
      to: 1
      duration: Tokens.animation.faster
    }
  }

  Behavior on width { Anim { duration: Tokens.animation.faster } }

  StyledIcon {
    anchors.verticalCenter: parent.verticalCenter
    source: Quickshell.iconPath("app")
    size: Tokens.layout.iconXL
  }

  StyledText {
    id: styledText
    anchors.verticalCenter: parent.verticalCenter
    text: root.currentName
    font.italic: true
    color: Tokens.palette.textSecondary
  }
}