import QtQuick
import Quickshell
import Quickshell.Wayland

import qs.services
import qs.components.containers

Variants {
  id: root
  model: Screens.screens

  BlankWindow {
    id: window

    required property ShellScreen modelData
    screen: modelData
    name: "background"

    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    color: "#000000"

    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }

    Loader {
      id: wallpaper
      asynchronous: true
      
      anchors.fill: parent
      active: true // When config appears change into config setting

      sourceComponent: Image {
        anchors.fill: parent

        source: "file://home/crazyb/Projects/dread-shell/assets/wallpaper/default_wallpaper.jpg" // temporary
        fillMode: Image.PreserveAspectCrop

        asynchronous: true
        retainWhileLoading: true
      }
    }
  }
}