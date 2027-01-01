import QtQuick
import QtQuick.Layouts
import Quickshell

import qs.components
import qs.config

Rectangle {
  id: root

  property int rowWidth: Tokens.layout.appIconTextWidth
  property int rowHeight: Tokens.layout.appIconTextHeight
  property int spacing: Tokens.layout.spacing2XS
  property int padding: Tokens.layout.pad2XS
  property string text: ""
  property string source: ""

  activeFocusOnTab: true
  color: hover.hovered ? Tokens.palette.hover : root.activeFocus ? Tokens.palette.focus : "transparent"

  Behavior on color {
    ColorAnim {}
  }

  implicitWidth: rowWidth + padding * 2
  implicitHeight: rowHeight + padding * 2

  radius: 8

  signal open()

  Keys.onEnterPressed: root.open()
  Keys.onReturnPressed: root.open()
  Keys.onRightPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
  Keys.onLeftPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)

  RowLayout {
    id: row
    anchors.verticalCenter: parent.verticalCenter
    width: root.rowWidth
    implicitHeight: root.rowHeight

    spacing: root.spacing

    Item {
      implicitHeight: Tokens.layout.iconXL
      implicitWidth: Tokens.layout.iconXL

      Layout.alignment: Qt.AlignVCenter
      Layout.leftMargin: parent.spacing
      
      StyledIcon {
        size: Tokens.layout.iconXL
        source: Quickshell.iconPath(root.source)
      }
    }

    StyledText {
      Layout.alignment: Qt.AlignVCenter
      Layout.fillWidth: true
      Layout.rightMargin: parent.spacing
      text: root.text
      font.pixelSize: Tokens.layout.fontSM
      elide: Text.ElideRight
    }
  }

  HoverHandler {
    id: hover
    cursorShape: Qt.PointingHandCursor
  }

  TapHandler {
    onTapped: root.open()
  }
}