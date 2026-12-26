pragma ComponentBehavior: Bound

import QtQuick

import qs.modules.bar.state
import qs.modules.applibrary
import qs.modules.fileexplorer
import qs.components.containers
import qs.components

ContentContainer {
  id: root

  paddingX: 20
  paddingY: 20
  contentItem.anchors.topMargin: 0
  
  required property PopoutState popoutState
  readonly property Content currentContent: root.contentItem.children.find(c => c.popoutActive) ?? null

  property bool activePopout: false
  property real contentWidth: currentContent ? currentContent.implicitWidth + paddingX * 2 : 0
  property real contentHeight: currentContent ? currentContent.implicitHeight + paddingY : 0
  property bool behaviorAnimate: false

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

  clip: true
  bottomRightRadius: 8
  bottomLeftRadius: 8
  implicitWidth: activePopout ? contentWidth : 0
  implicitHeight: activePopout ? contentHeight : 0

  SequentialAnimation {
    id: openAnim
    running: false

    Anim {
      target: root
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
      target: root
      property: "implicitHeight"
      from: root.contentHeight
      to: 0
    }

    ScriptAction {
      script: root.activePopout = false
    }
  }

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