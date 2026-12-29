pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.modules.bar.state
import qs.modules.applibrary
import qs.modules.fileexplorer
import qs.components.containers
import qs.components
import qs.config

FocusScope {
  id: root

  required property PopoutState popoutState
  readonly property Content currentContent: container.contentItem.children.find(c => c.popoutActive) ?? null

  property bool activePopout: false
  property real contentWidth: currentContent ? currentContent.implicitWidth + container.paddingX * 2 : 0
  property real contentHeight: currentContent ? currentContent.implicitHeight + container.paddingY : 0
  property bool behaviorAnimate: false

  readonly property Region blurRegion: container.blurRegion

  implicitWidth: container.implicitWidth
  implicitHeight: container.implicitHeight

  Keys.onEscapePressed: popoutState.closePopout()

  Connections {
    target: root.popoutState
    function onOpened() {
      closeAnim.stop();
      root.activePopout = true;
      openAnim.restart();
    }
    function onClosed() {
      openAnim.stop();
      closeAnim.restart();
    }
  }

  SequentialAnimation {
    id: openAnim
    running: false

    Anim {
      target: container
      property: "implicitHeight"
      from: 0
      to: root.contentHeight
    }

    ScriptAction {
      script: root.behaviorAnimate = true
    }
  }

  SequentialAnimation {
    id: closeAnim
    running: false

    ScriptAction {
      script: root.behaviorAnimate = false
    }

    Anim {
      target: container
      property: "implicitHeight"
      from: root.contentHeight
      to: 0
    }

    ScriptAction {
      script: root.activePopout = false
    }
  }

  ContentContainer {
    id: container

    paddingX: Tokens.layout.padLG
    paddingY: Tokens.layout.padLG
    contentItem.anchors.topMargin: 0

    clip: true
    bottomRightRadius: Tokens.layout.radius2XS
    bottomLeftRadius: Tokens.layout.radius2XS
    implicitWidth: root.activePopout ? root.contentWidth : 0
    implicitHeight: root.activePopout ? root.contentHeight : 0

    Behavior on implicitWidth {
      enabled: root.behaviorAnimate
      Anim {}
    }

    Behavior on implicitHeight {
      enabled: root.behaviorAnimate
      Anim {}
    }

    // App library
    Content {
      popoutName: "applibrary"
      sourceComponent: AppLibrary {
        popoutState: root.popoutState
      }
    }

    // Widgets
    Content {
      popoutName: "fileexplorer"
      sourceComponent: FilesWrapper {}
    }

    // System tray
    Content {
      popoutName: "power"
      sourceComponent: Power {}
    }

    Content {
      popoutName: "battery"
      sourceComponent: Battery {}
    }

    Content {
      popoutName: "network"
      sourceComponent: Network {}
    }

    Content {
      popoutName: "audio"
      sourceComponent: Audio {}
    } 
  }

  component Content: Loader {
    id: content

    required property string popoutName
    readonly property bool popoutActive: root.popoutState.currentPopout === popoutName
    readonly property bool shown: root.activePopout && popoutActive

    function focusItem() { if (shown) (item as Item)?.forceActiveFocus(); }
    onLoaded: focusItem()
    onEnabledChanged: focusItem()
    
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter

    active: false
    opacity: 0
    enabled: shown

    states: State {
      name: "active"
      when: content.shown

      PropertyChanges {
        content.active: true
        content.opacity: 1
      }
    }

    transitions: [
      Transition {
        from: ""
        to: "active"

        SequentialAnimation {
          PropertyAction { property: "active" }
          Anim { property: "opacity" }
        }
      },
      Transition {
        from: "active"
        to: ""

        SequentialAnimation {
          Anim { property: "opacity" }
          PropertyAction { property: "active" }
        }
      }
    ]
  }
}