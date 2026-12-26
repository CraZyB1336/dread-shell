import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Hyprland

import qs.components
import qs.config

Row {
  id: root

  readonly property list<HyprlandToplevel> toplevels: Hyprland.focusedWorkspace?.toplevels ? Hyprland.focusedWorkspace.toplevels.values : []
  readonly property string activeAppName: toplevels.find(t => t.activated)?.title ?? "DESKTOP"
  property string currentName: "DESKTOP"

  width: implicitWidth

  spacing: 12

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

  IconImage {
    anchors.verticalCenter: parent.verticalCenter
    source: Quickshell.iconPath("app")
    implicitSize: 24 // TODO Config
    backer.smooth: true
    mipmap: true
  }

  StyledText {
    id: styledText
    anchors.verticalCenter: parent.verticalCenter
    text: root.currentName
    font.italic: true
    color: "#8e8e8e"
  }
}