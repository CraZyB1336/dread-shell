pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Dread.Directory

import qs.components
import qs.services

ColumnLayout {
  id: root
  Layout.fillWidth: true
  Layout.fillHeight: true

  spacing: 0

  DirectoryModel {
    id: dirModel
    path: "~"
  }

  RowLayout {
    Layout.fillWidth: true

    Item { implicitWidth: 2 }

    StyledText {
      Layout.alignment: Qt.AlignVCenter
      Layout.fillWidth: true
      text: "Name"
      font.pixelSize: 14
      color: "#424242"
    }

    Rectangle {
      implicitHeight: parent.implicitHeight
      implicitWidth: 1
      color: "#424242"
    }

    StyledText {
      Layout.alignment: Qt.AlignVCenter
      Layout.preferredWidth: 60
      text: "Size"
      font.pixelSize: 14
      color: "#424242"
    }

    Rectangle {
      implicitHeight: parent.implicitHeight
      implicitWidth: 1
      color: "#424242"
    }

    StyledText {
      Layout.alignment: Qt.AlignVCenter
      Layout.preferredWidth: 72
      text: "Modified"
      font.pixelSize: 14
      color: "#424242"
    }
  }

  Rectangle {
    Layout.fillWidth: true
    implicitHeight: 1
    color: "#424242"
  }

  StyledListView {
    id: listView
    Layout.fillHeight: true
    Layout.fillWidth: true

    model: dirModel

    delegate: Item {
      id: fileRow
      required property var modelData
      required property int index
      width: ListView.view.width
      height: fileRowContainer.height

      activeFocusOnTab: true

      Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
      Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)

      onActiveFocusChanged: listView.ensureIndexVisible(index)

      RowLayout {
        id: fileRowContainer
        width: parent.width
        height: implicitHeight + 8

        activeFocusOnTab: false

        Item { implicitWidth: 2 }

        Item {
          Layout.alignment: Qt.AlignVCenter
          implicitHeight: 16
          implicitWidth: 16

          StyledIcon {
            id: icon
            asynchronous: true
            size: 16 // CONFIG
            source: Quickshell.iconPath(fileRow.modelData.iconName, "app")
            activeFocusOnTab: false
          }
        }

        StyledText {
          Layout.alignment: Qt.AlignVCenter
          Layout.fillWidth: true
          text: fileRow.modelData.name
          font.pixelSize: 14
          elide: Text.ElideRight
          activeFocusOnTab: false
        }

        Rectangle {
          Layout.fillHeight: true
          implicitWidth: 1
          color: "#424242"
          activeFocusOnTab: false
        }

        StyledText {
          Layout.alignment: Qt.AlignVCenter
          Layout.preferredWidth: 60
          text: fileRow.modelData.isDir ? "" : Files.formatSize(fileRow.modelData.size)
          font.pixelSize: 14
          activeFocusOnTab: false
        }

        Rectangle {
          Layout.fillHeight: true
          implicitWidth: 1
          color: "#424242"
          activeFocusOnTab: false
        }

        StyledText {
          Layout.alignment: Qt.AlignVCenter
          Layout.preferredWidth: 72
          text: Qt.formatDateTime(fileRow.modelData.modified, "dd.MM.yy")
          font.pixelSize: 14
          activeFocusOnTab: false
        }
      }

      Rectangle {
        anchors.fill: parent
        radius: 4
        color: fileRow.activeFocus ? '#2affffff' : hover.hovered ? "#1affffff" : 'transparent'
        activeFocusOnTab: false
      }

      HoverHandler {
        id: hover
      }

      TapHandler {
        onTapped: fileRow.forceActiveFocus(true)
      }
    }
  }
}