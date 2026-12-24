import QtQuick
import Quickshell.Widgets

import qs.components
import qs.services

FocusScope {
  id: root

  implicitHeight: row.implicitHeight + 12
  implicitWidth: row.implicitWidth

  Row {
    id: row
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
    spacing: 32

    IconText {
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

    implicitHeight: 24 + 32
    implicitWidth: 24 + 32

    activeFocusOnTab: true

    Keys.onReturnPressed: activated()
    Keys.onEnterPressed: activated()
    Keys.onRightPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
    Keys.onLeftPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)

    Behavior on opacity { Anim {} }

    IconImage {
      anchors.centerIn: parent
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

    Rectangle {
      implicitHeight: parent.implicitHeight
      implicitWidth: parent.implicitHeight
      radius: parent.implicitHeight
      color: iconText.activeFocus ? "#1affffff" : "transparent"

      Behavior on color { ColorAnim {} }
    }

    HoverHandler {
      id: hover
      onHoveredChanged: {
        if (hovered) iconText.forceActiveFocus(true);
        else iconText.focus = false;
      }
      cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
      onTapped: { iconText.activated(); }
    }
  }
}