pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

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
  property bool iconEnabled: false
  property string iconPath: "search"

  color: fieldText.activeFocus ? '#1affffff' : 'transparent'

  implicitWidth: Math.max(rowContainer.implicitWidth, placeholderLabel.implicitWidth + paddingX * 2)
  implicitHeight: Math.max(fieldText.implicitHeight, placeholderLabel.implicitHeight + paddingY * 2)

  border.width: 1
  border.color: fieldText.activeFocus ? '#8e8e8e' : '#424242' // TODO change to config
  radius: 4

  opacity: disabled ? 0.5 : 1.0

  Behavior on color { ColorAnim {} }
  Behavior on opacity { Anim {} }

  Item {
    id: contentArea
    anchors.fill: parent

    Row {
      id: rowContainer
      anchors.fill: parent
      anchors.leftMargin: spacing
      spacing: root.paddingX

      Image {
        id: icon
        visible: root.iconEnabled
        anchors.verticalCenter: parent.verticalCenter
        width: styledField.height - root.paddingY * 2
        fillMode: Image.PreserveAspectFit
        source: Quickshell.iconPath(root.iconPath)
        smooth: true
        mipmap: true
      }

      TextInput {
        id: styledField

        width: text === "" ? placeholderLabel.width : implicitWidth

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
          anchors.verticalCenter: parent.verticalCenter
          visible: styledField.text.length === 0
          font: styledField.font
          text: root.placeholder
          opacity: 0.5
        }
      }
    }
  }

  HoverHandler {
    cursorShape: Qt.IBeamCursor
  }
}