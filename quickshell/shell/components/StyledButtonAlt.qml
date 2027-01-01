pragma ComponentBehavior: Bound

import QtQuick

import qs.components
import qs.config

Item {
  id: root

  property int paddingX: Tokens.layout.padXS
  property int paddingY: Tokens.layout.pad2XS

  default property alias content: contentArea.data
  readonly property alias contentItem: contentArea
  property alias buttonText: styledText
  required property string text
  property bool disabled: false

  signal clicked()

  implicitHeight: buttonText.implicitHeight + paddingY * 2
  implicitWidth: buttonText.implicitWidth

  opacity: disabled ? Tokens.palette.disabledPercentage : hover.hovered ? Tokens.palette.hoverPercentage : 1.0

  Keys.onReturnPressed: if (!disabled) clicked()
  Keys.onEnterPressed: if (!disabled) clicked()

  activeFocusOnTab: true

  Behavior on opacity { Anim {} }

  Item {
    id: contentArea
    anchors.fill: parent

    StyledText {
      anchors.centerIn: parent
      id: styledText
      font.pixelSize: Tokens.layout.fontSM
      text: root.text
    }
  }

  Rectangle {
    width: root.focus ? root.implicitWidth : 0
    implicitHeight: Tokens.layout.borderWidth
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    color: Tokens.palette.textPrimary

    Behavior on width { Anim {} }
  }

  HoverHandler {
    id: hover
    cursorShape: Qt.PointingHandCursor
    blocking: true
  }

  TapHandler {
    enabled: !root.disabled
    onTapped: root.clicked()
  }
}