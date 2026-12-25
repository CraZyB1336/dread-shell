import QtQuick
import Quickshell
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

    TrayIconText {
      source: "logout"
      text: "LOGOUT"
      onActivated: Session.request("logout")
    }
    
    TrayIconText {
      source: "reboot"
      text: "REBOOT"
      onActivated: Session.request("reboot")
    }

    TrayIconText {
      source: "power"
      text: "POWER OFF"
      onActivated: Session.request("poweroff")
    }

    TrayIconText {
      source: "lock"
      text: "LOCK"
      onActivated: Session.request("lock")
    }
  }

  component TrayIconText: IconText {
    id: iconText
    implicitSize: 24
    padding: 16

    signal activated()

    activeFocusOnTab: true

    Keys.onReturnPressed: activated()
    Keys.onEnterPressed: activated()
    Keys.onRightPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
    Keys.onLeftPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)

    Behavior on opacity { Anim {} }

    Rectangle {
      implicitHeight: parent.implicitHeight
      implicitWidth: parent.implicitHeight
      radius: parent.implicitHeight
      color: iconText.activeFocus ? "#1affffff" : "transparent"

      Behavior on color { ColorAnim {} }
    }

    FocusHoverHandler {
      item: iconText
    }

    TapHandler {
      onTapped: { iconText.activated(); }
    }
  }
}