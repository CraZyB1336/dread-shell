import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower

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
        id: clockText
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 12
        height: 112

        Text {
          anchors.verticalCenter: parent.verticalCenter
          color: "white"
          text: Qt.formatDateTime(clock.date, "hh")
          font.family: "Instrument Serif"
          font.pixelSize: 180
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
          font.pixelSize: 180
        }
      }

      RowLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8
        width: clockText.implicitWidth

        Text {
          id: dateText
          Layout.alignment: Qt.AlignVCenter
          color: "white"
          text: Qt.formatDateTime(clock.date, "dd. MMM yyyy")
          font.family: "Instrument Serif"
          font.pixelSize: 26
        }

        Item {Layout.fillWidth: true}

        Battery {
          id: battery
          Layout.alignment: Qt.AlignVCenter
          implicitHeight: 20
          percentage: UPower.displayDevice.percentage
        }

        Text {
          Layout.alignment: Qt.AlignVCenter
          color: "white"
          text: UPower.displayDevice.isLaptopBattery ? `${UPower.displayDevice.percentage * 100}%` : "100%"
          font.family: "Instrument Serif"
          font.pixelSize: 26
        }
      }

      StyledField {
        id: userField
        anchors.horizontalCenter: parent.horizontalCenter
        visible: Auth.loginMode
        placeholder: "Username"
        text: Auth.username
        fontPixelSize: 16

        implicitWidth: 340
        implicitHeight: 40

        onSubmitted: text => {
          Auth.username = text;
          passwordField.grabFocus();
        }
      }

      Item {implicitHeight: 16; width: 16}

      StyledField {
        id: passwordField

        anchors.horizontalCenter: parent.horizontalCenter
        password: true
        placeholder: "Password"
        fontPixelSize: 16
        
        implicitWidth: 340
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