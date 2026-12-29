pragma ComponentBehavior: Bound

import QtQuick

import qs.components
import qs.services
import qs.config

ItemWrapper {
  id: root
  popout: "clock"

  Item {
    implicitWidth: Tokens.layout.clockWidth
    implicitHeight: Tokens.layout.clockHeight

    StyledText {
      id: clockText
      text: ":"
      anchors.centerIn: parent

      StyledText {
        id: hour
        text: Time.hourStr
        anchors.right: parent.left
        anchors.rightMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        font.letterSpacing: 2
        font.pixelSize: Tokens.layout.fontLG
      }

      StyledText {
        id: minutes
        text: Time.minuteStr
        anchors.left: parent.right
        anchors.leftMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        font.letterSpacing: 2
        font.pixelSize: Tokens.layout.fontLG
      }
    }
  }
}