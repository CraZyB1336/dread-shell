import QtQuick
import Quickshell.Widgets

import qs.components
import qs.services

FocusScope {
  id: root

  implicitHeight: row.implicitHeight
  implicitWidth: row.implicitWidth + 32

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 32

    IconText {
      focus: true
      source: "file://home/crazyb/Projects/dread-shell/assets/icons/logout.svg"
      text: "LOGOUT"
      onActivated: Session.request("logout")
    }
    
    IconText {
      source: "file://home/crazyb/Projects/dread-shell/assets/icons/reboot.svg"
      text: "REBOOT"
      onActivated: Session.request("reboot")
    }

    IconText {
      source: "file://home/crazyb/Projects/dread-shell/assets/icons/power.svg"
      text: "POWER OFF"
      onActivated: Session.request("poweroff")
    }

    IconText {
      source: "file://home/crazyb/Projects/dread-shell/assets/icons/lock.svg"
      text: "LOCK"
      onActivated: Session.request("lock")
    }
  }

  component IconText: Item {
    id: iconText
    required property string source
    required property string text
    signal activated()

    implicitHeight: 24 + 16 * 2
    implicitWidth: 24 + 16 * 2

    activeFocusOnTab: true

    Keys.onReturnPressed: activated()
    Keys.onEnterPressed: activated()
    Keys.onRightPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
    Keys.onLeftPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)

    opacity: focus ? 0.5 : hover.hovered ? 0.5 : 1.0

    IconImage {
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.top: parent.top
      source: iconText.source
      implicitSize: 24
      mipmap: true

      StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 12
        text: iconText.text
        font.pixelSize: 12
      }
    }

    HoverHandler { id: hover }

    TapHandler {
      onTapped: iconText.activated()
    }
  }
}