pragma ComponentBehavior: Bound

import QtQuick

Item {
  id: root

  property int paddingX: 12
  property int paddingY: 8

  default property alias content: contentArea.data
  readonly property alias contentItem: contentArea
  property alias buttonText: styledText
  required property string text
  property bool disabled: false

  signal clicked()

  implicitHeight: buttonText.implicitHeight + paddingY * 2
  implicitWidth: buttonText.implicitWidth

  opacity: disabled ? 0.5 : 1.0

  Keys.onReturnPressed: clicked()
  Keys.onEnterPressed: clicked()

  activeFocusOnTab: true

  Behavior on opacity { Anim {} }

  Item {
    id: contentArea
    anchors.fill: parent

    StyledText {
      anchors.centerIn: parent
      id: styledText
      font.pixelSize: 14
      text: root.text
    }
  }

  Rectangle {
    width: root.focus ? root.implicitWidth : 0
    implicitHeight: 1
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    color: "#ffffff" // TODO config

    Behavior on width { Anim {} }
  }

  HoverHandler {
    id: hover
    onHoveredChanged: {
      if (hovered) root.forceActiveFocus(true);
      else root.focus = false;
    }
    cursorShape: Qt.PointingHandCursor
  }

  TapHandler {
    onTapped: root.clicked()
  }
}