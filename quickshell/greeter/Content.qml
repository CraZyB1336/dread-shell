import QtQuick
import QtQuick.Layouts
import Quickshell

import qs

Item {
  id: root
  anchors.fill: parent

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  RowLayout {
    anchors.fill: parent;

    Column {
      Layout.fillWidth: true
      Layout.preferredWidth: 1
    }

    Column {
      Layout.fillWidth: true
      Layout.preferredWidth: 1
      spacing: 8

      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 12
        anchors.bottomMargin: 16

        Text {
          anchors.verticalCenter: parent.verticalCenter
          color: "white"
          text: Qt.formatDateTime(clock.date, "hh")
          font.family: "Instrument Serif"
          font.pixelSize: 140
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          color: "white"
          text: ":"
          font.family: "Instrument Serif"
          font.pixelSize: 120
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          color: "white"
          text: Qt.formatDateTime(clock.date, "mm")
          font.family: "Instrument Serif"
          font.pixelSize: 140
        }
      }

      StyledField {
        id: userField
        anchors.horizontalCenter: parent.horizontalCenter
        visible: Auth.loginMode
        placeholder: "Username"
        text: Auth.username

        onSubmitted: text => {
          Auth.username = text;
          passwordField.grabFocus();
        }
      }

      StyledField {
        id: passwordField

        anchors.horizontalCenter: parent.horizontalCenter
        password: true
        placeholder: "Password"
        fontPixelSize: 16
        
        implicitWidth: 280
        implicitHeight: 40

        textFocus: !Auth.loginMode;

        onSubmitted: text => {
          if (!Auth.loginMode)
            Auth.username = userField.text;
          Auth.authenticate(text);
        }
      }
    }
  }
}