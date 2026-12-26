import QtQuick
import QtQuick.Layouts
import Quickshell

import qs.components

Rectangle {
  id: root

  property real rowWidth: 144 // TODO CONFIG
  property real rowHeight: 24
  property real spacing: 8
  property real padding: 8
  property string text: ""
  property string source: ""

  activeFocusOnTab: true
  color: root.activeFocus ? "#1affffff" : "transparent"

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

    Image {
      Layout.alignment: Qt.AlignVCenter
      Layout.preferredHeight: 24
      Layout.preferredWidth: 24
      Layout.leftMargin: parent.spacing
      fillMode: Image.PreserveAspectFit
      source: Quickshell.iconPath(root.source)
      smooth: true
      mipmap: true
    }

    StyledText {
      Layout.alignment: Qt.AlignVCenter
      Layout.fillWidth: true
      Layout.rightMargin: parent.spacing
      text: root.text
      font.pixelSize: 14
      elide: Text.ElideRight
    }
  }

  FocusHoverHandler {
    item: root
  }

  TapHandler {
    onTapped: root.open()
  }
}