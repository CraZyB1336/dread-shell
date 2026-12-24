pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.modules.bar.state
import qs.components.containers
import qs.components

ContentContainer {
  id: root

  paddingX: 20
  paddingY: 20
  
  required property PopoutState popoutState
  readonly property Content currentContent: root.contentItem.children.find(c => c.popoutActive) ?? null

  property bool activePopout: false
  property real contentWidth: currentContent ? currentContent.implicitWidth + paddingX * 2 : 0
  property real contentHeight: currentContent ? currentContent.implicitHeight + paddingY * 2 : 0
  property bool behaviorAnimate: false

  Keys.onEscapePressed: popoutState.closePopout()

  Connections {
    target: root.popoutState
    function onOpened() {
      root.activePopout = true;
      openAnim.running = true;
    }
    function onClosed() {
      closeAnim.running = true;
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

  component Content: Loader {
    id: content

    required property string popoutName
    readonly property bool popoutActive: root.popoutState.currentPopout === popoutName
    
    anchors.centerIn: parent
    active: root.activePopout && popoutActive // for now the same, but later on animation change
    onLoaded: (item as Item)?.forceActiveFocus()
  } 
}