import QtQuick

import qs

Rectangle {
  id: root

  property alias text: input.text
  property bool password: false
  property string placeholder: ""
  property bool fieldEnabled: true
  property int fontPixelSize: 12
  property bool textFocus: false

  signal submitted(string text)

  function grabFocus() {
    input.forceActiveFocus();
  }

  implicitWidth: 120
  implicitHeight: 40
  color: "transparent"
  border.width: 1
  border.color: input.activeFocus ? "#ffffff" : '#5e5e5e'

  TextInput {
    id: input

    anchors.fill: parent
    anchors.leftMargin: 16
    anchors.rightMargin: 16
    anchors.topMargin: 4
    anchors.bottomMargin: 4

    verticalAlignment: TextInput.AlignVCenter
    color: "#ffffff"
    selectionColor: '#410a0a'
    selectedTextColor: "#ffffff"
    font.family: "Noto Sans"
    font.pixelSize: root.fontPixelSize
    font.letterSpacing: 4
    clip: true
    enabled: root.fieldEnabled
    echoMode: root.password ? TextInput.Password : TextInput.Normal
    passwordCharacter: "*"
    focus: root.textFocus

    onAccepted: root.submitted(input.text)

    Text {
      anchors.verticalCenter: parent.verticalCenter
      visible: input.text.length === 0
      text: root.placeholder
      color: '#5e5e5e'
      font: input.font
    }
  }
}