pragma ComponentBehavior: Bound

import QtQuick

import qs.components
import qs.services

ItemWrapper {
  id: root
  popout: "clock"

  Item {
    implicitWidth: 52 // TODO change to config
    implicitHeight: 20

    StyledHeader {
      id: clockText
      text: ":"
      anchors.centerIn: parent

      StyledHeader {
        id: hour
        text: Time.hourStr
        anchors.right: parent.left
        anchors.rightMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        font.letterSpacing: 2
        font.pixelSize: 20
      }

      StyledHeader {
        id: minutes
        text: Time.minuteStr
        anchors.left: parent.right
        anchors.leftMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        font.letterSpacing: 2
        font.pixelSize: 20
      }
    }
  }
}