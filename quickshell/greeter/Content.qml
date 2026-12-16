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
          color: "#ffffff"
          text: Qt.formatDateTime(clock.date, "hh")
          font.family: "Instrument Serif"
          font.pixelSize: 180
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          color: "#ffffff"
          text: ":"
          font.family: "Instrument Serif"
          font.pixelSize: 120
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          color: "#ffffff"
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
          color: "#ffffff"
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
          color: "#ffffff"
          text: UPower.displayDevice.isLaptopBattery ? `${UPower.displayDevice.percentage * 100}%` : "100%"
          font.family: "Instrument Serif"
          font.pixelSize: 26
        }
      }

      Item {
        implicitWidth: 1
        implicitHeight: 12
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

        enabled: !Auth.busy

        onTextChanged: {
          Auth.username = text;
        }

        onSubmitted: (text) => {
          Auth.username = text;
          passwordField.grabFocus();
        }
      }

      StyledField {
        id: passwordField

        anchors.horizontalCenter: parent.horizontalCenter
        password: Auth.hiddenPassword
        placeholder: "Password"
        fontPixelSize: 16
        
        implicitWidth: 340
        implicitHeight: 40

        textFocus: !Auth.loginMode;
        enabled: !Auth.busy

        onSubmitted: (text) => {
          if (!Auth.loginMode)
            Auth.username = userField.text;
          Auth.authenticate(text);
        }

        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          anchors.top: parent.bottom
          anchors.topMargin: 8
          color: "#ffffff"
          text: Auth.message
          font.family: "Noto Sans"
          font.pixelSize: 20
        }

        Rectangle {
          anchors.verticalCenter: parent.verticalCenter
          anchors.right: parent.right
          anchors.rightMargin: 16
          implicitWidth: 16
          implicitHeight: 16
          color: "transparent"

          border.width: 1
          border.color: Auth.busy ? "#5e5e5e" : "#ffffff"

          Rectangle {
            anchors.centerIn: parent
            implicitHeight: 12
            implicitWidth: 12
            color: Auth.hiddenPassword ? "transparent" : Auth.busy ? "#5e5e5e" : "#ffffff"
          }

          MouseArea {
            anchors.fill: parent
            onClicked: Auth.hiddenPassword = !Auth.hiddenPassword
          }
        }
      }
    }
  }
}