import QtQuick
import Quickshell
import Quickshell.Wayland

import qs

ShellRoot {
  id: root

  Connections {
    target: Quickshell

    function onLastWindowClosed() { Qt.quit(); }
  }

  WlSessionLock {
    id: sessionLock
    locked: Auth.lock

    WlSessionLockSurface {
      id: sessionSurface
      color: 'transparent'

      Content {}
    }
  }

  // // ---------------------------------------------------------------- windows

  // // Login: a fullscreen overlay layer over the bare Hyprland background.
  // Variants {
  //   model: root.lockMode ? [] : Quickshell.screens

  //   // qmllint disable uncreatable-type
  //   PanelWindow {
  //   // qmllint enable uncreatable-type
  //     required property var modelData

  //     screen: modelData
  //     color: "transparent"
  //     WlrLayershell.layer: WlrLayer.Overlay
  //     WlrLayershell.namespace: "dread:login"
  //     WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  //     anchors {
  //       top: true
  //       bottom: true
  //       left: true
  //       right: true
  //     }

  //     LoginPanel {
  //       anchors.fill: parent
  //     }
  //   }
  // }

  // // Lock: the same panel, on a session lock surface per screen.
  // WlSessionLock {
  //   id: lock

  //   locked: root.lockMode

  //   WlSessionLockSurface {
  //     color: "transparent"

  //     LoginPanel {
  //       anchors.fill: parent
  //     }
  //   }
  // }

  // // ------------------------------------------------------------------- views

  // SystemClock {
  //   id: clock

  //   precision: SystemClock.Minutes
  // }

  // component Field: Rectangle {
  //   id: field

  //   property alias text: input.text
  //   property bool password: false
  //   property string placeholder: ""

  //   signal submitted(string text)

  //   function grabFocus() {
  //     input.forceActiveFocus();
  //   }

  //   implicitWidth: 280
  //   implicitHeight: 40
  //   radius: 8
  //   color: "#1a1a1a"
  //   border.width: 1
  //   border.color: input.activeFocus ? "#351010" : "#2a2a2a"

  //   TextInput {
  //     id: input

  //     anchors.fill: parent
  //     anchors.leftMargin: 12
  //     anchors.rightMargin: 12

  //     verticalAlignment: TextInput.AlignVCenter
  //     color: "#f0f0f0"
  //     selectionColor: "#351010"
  //     selectedTextColor: "#ffffff"
  //     font.pixelSize: 15
  //     clip: true
  //     enabled: !root.busy
  //     echoMode: field.password ? TextInput.Password : TextInput.Normal
  //     passwordCharacter: "•"

  //     onAccepted: field.submitted(input.text)

  //     Text {
  //       anchors.verticalCenter: parent.verticalCenter
  //       visible: input.text.length === 0
  //       text: field.placeholder
  //       color: "#6a6a6a"
  //       font: input.font
  //     }
  //   }
  // }

  // component LoginPanel: Item {
  //   Rectangle {
  //     anchors.fill: parent
  //     // Lock mode has to hide the desktop; login mode lets the bare Hyprland
  //     // background show through.
  //     color: root.lockMode ? "#f2000000" : "#80000000"
  //   }

  //   Column {
  //     anchors.centerIn: parent
  //     spacing: 6

  //     Text {
  //       anchors.horizontalCenter: parent.horizontalCenter
  //       text: Qt.formatDateTime(clock.date, "HH:mm")
  //       color: "#f0f0f0"
  //       font.pixelSize: 72
  //       font.weight: Font.Light
  //     }

  //     Text {
  //       anchors.horizontalCenter: parent.horizontalCenter
  //       bottomPadding: 24
  //       text: Qt.formatDateTime(clock.date, "dddd d MMMM")
  //       color: "#9a9a9a"
  //       font.pixelSize: 16
  //     }

  //     Field {
  //       id: userField

  //       anchors.horizontalCenter: parent.horizontalCenter
  //       visible: !root.lockMode
  //       placeholder: "Username"
  //       text: root.username

  //       onSubmitted: text => {
  //         root.username = text;
  //         passwordField.grabFocus();
  //       }
  //     }

  //     Text {
  //       anchors.horizontalCenter: parent.horizontalCenter
  //       visible: root.lockMode
  //       bottomPadding: 6
  //       text: root.username
  //       color: "#f0f0f0"
  //       font.pixelSize: 18
  //     }

  //     Field {
  //       id: passwordField

  //       anchors.horizontalCenter: parent.horizontalCenter
  //       password: true
  //       placeholder: "Password"

  //       onSubmitted: text => {
  //         if (!root.lockMode)
  //           root.username = userField.text;
  //         root.authenticate(text);
  //       }
  //     }

  //     Text {
  //       anchors.horizontalCenter: parent.horizontalCenter
  //       topPadding: 6
  //       width: passwordField.width
  //       horizontalAlignment: Text.AlignHCenter
  //       wrapMode: Text.WordWrap
  //       text: root.message
  //       color: root.error ? "#e06060" : "#9a9a9a"
  //       font.pixelSize: 13
  //     }
  //   }

  //   Connections {
  //     target: root

  //     function onRejected() {
  //       passwordField.text = "";
  //       passwordField.grabFocus();
  //     }
  //   }

  //   Component.onCompleted: passwordField.grabFocus()
  // }
}
