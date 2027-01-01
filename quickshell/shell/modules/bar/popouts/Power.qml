import QtQuick

import qs.components
import qs.services
import qs.config

FocusScope {
  id: root

  implicitHeight: row.implicitHeight + Tokens.layout.pad2XS
  implicitWidth: row.implicitWidth

  Row {
    id: row
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
    spacing: Tokens.layout.spacing2XL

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
    implicitSize: Tokens.layout.sizeXL
    padding: Tokens.layout.padBase

    signal activated()

    activeFocusOnTab: true

    Keys.onReturnPressed: activated()
    Keys.onEnterPressed: activated()
    Keys.onRightPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
    Keys.onLeftPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)

    Rectangle {
      implicitHeight: parent.implicitHeight
      implicitWidth: parent.implicitHeight
      radius: parent.implicitHeight
      color: hover.hovered ? Tokens.palette.hover : iconText.activeFocus ? Tokens.palette.focus : "transparent"

      Behavior on color { ColorAnim {} }
    }

    HoverHandler {
      id: hover
    }

    TapHandler {
      onTapped: { iconText.activated(); }
    }
  }
}