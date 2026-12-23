pragma ComponentBehavior: Bound

import QtQuick

Rectangle {
  id: root

  property int paddingX: 12
  property int paddingY: 8

  default property alias content: contentArea.data
  readonly property alias contentItem: contentArea
  property alias fieldText: styledField
  property alias text: styledField.text
  property string placeholder
  property bool disabled: false

  color: 'transparent'

  implicitWidth: Math.max(styledField.implicitWidth, placeholderLabel.implicitWidth + paddingX * 2)
  implicitHeight: Math.max(styledField.implicitHeight, placeholderLabel.implicitHeight + paddingY * 2)

  border.width: 1
  border.color: styledField.activeFocus ? '#8e8e8e' : '#424242' // TODO change to config
  radius: 4

  opacity: disabled ? 0.5 : 1.0

  Item {
    id: contentArea
    anchors.fill: parent

    TextInput {
      id: styledField
      anchors.fill: parent

      // padding inside the input, so the padded area is clickable too
      leftPadding: root.paddingX
      rightPadding: root.paddingX
      topPadding: root.paddingY
      bottomPadding: root.paddingY
      verticalAlignment: TextInput.AlignVCenter
      clip: true

      activeFocusOnPress: true
      activeFocusOnTab: true
      enabled: !root.disabled

      color: placeholderLabel.color
      font.family: "Satoshi"
      font.letterSpacing: 1
      font.pixelSize: 14
      passwordCharacter: "*"

      StyledText {
        id: placeholderLabel
        x: root.paddingX
        anchors.verticalCenter: parent.verticalCenter
        visible: styledField.text.length === 0
        font: styledField.font
        text: root.placeholder
        opacity: 0.5
      }
    }
  }

  HoverHandler {
    cursorShape: Qt.IBeamCursor
  }
}