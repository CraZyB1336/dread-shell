pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.config

Rectangle {
  id: root

  property int paddingX: Tokens.layout.padXS
  property int paddingY: Tokens.layout.pad2XS

  default property alias content: contentArea.data
  readonly property alias contentItem: contentArea
  property alias fieldText: styledField
  property alias text: styledField.text
  property alias icon: iconImage
  property alias itemsRow: rowContainer
  property string placeholder
  property bool disabled: false
  property bool iconEnabled: false
  property string iconPath: "search"

  color: fieldText.activeFocus ? Tokens.palette.focus : 'transparent'

  implicitWidth: Math.max(rowContainer.implicitWidth, placeholderLabel.implicitWidth + paddingX * 2)
  implicitHeight: Math.max(fieldText.implicitHeight, placeholderLabel.implicitHeight + paddingY * 2)

  border.width: Tokens.layout.borderWidth
  border.color: fieldText.activeFocus ? Tokens.palette.borderFocus : Tokens.palette.border
  radius: Tokens.layout.radius3XS

  opacity: disabled ? Tokens.palette.disabledPercentage : hover.hovered ? Tokens.palette.hoverPercentage : 1.0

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

      StyledIcon {
        id: iconImage
        visible: root.iconEnabled
        anchors.verticalCenter: parent.verticalCenter
        size: styledField.height - root.paddingY * 2
        source: Quickshell.iconPath(root.iconPath)
      }

      TextInput {
        id: styledField

        width: {
          const w = implicitWidth;
          return text === "" ? placeholderLabel.width : w;
        }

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
        font.pixelSize: Tokens.layout.fontSM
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
    id: hover
    cursorShape: Qt.PointingHandCursor
    blocking: true
  }

  TapHandler {
    onTapped: root.fieldText.forceActiveFocus(true);
  }
}