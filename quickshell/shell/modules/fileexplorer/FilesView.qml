pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Dread.Directory

import qs.components
import qs.services
import qs.config

ColumnLayout {
  id: root

  required property DirectoryModel dirModel
  readonly property int sizeColumnWidth: 60
  readonly property int modifiedColumnWidth: 72

  Layout.fillWidth: true
  Layout.fillHeight: true

  spacing: 0

  RowLayout {
    Layout.fillWidth: true

    Item { implicitWidth: 2 }

    StyledText {
      Layout.alignment: Qt.AlignVCenter
      Layout.fillWidth: true
      text: "Name"
      font.pixelSize: 14
      color: Tokens.palette.textTertiary
    }

    Item { implicitWidth: 1 }

    StyledText {
      Layout.alignment: Qt.AlignVCenter
      Layout.preferredWidth: 60
      text: "Size"
      font.pixelSize: 14
      color: Tokens.palette.textTertiary
    }

    Item { implicitWidth: 1 }

    StyledText {
      Layout.alignment: Qt.AlignVCenter
      Layout.preferredWidth: 72
      text: "Modified"
      font.pixelSize: 14
      color: Tokens.palette.textTertiary
    }
  }

  Rectangle {
    Layout.fillWidth: true
    implicitHeight: 1
    color: Tokens.palette.border
  }

  Item {
    Layout.fillHeight: true
    Layout.fillWidth: true

    RowLayout {
      anchors.fill: parent

      Item { Layout.fillWidth: true }

      Rectangle {
        Layout.fillHeight: true
        implicitWidth: 1
        color: Tokens.palette.border
      }

      Item { Layout.preferredWidth: root.sizeColumnWidth }

      Rectangle {
        Layout.fillHeight: true
        implicitWidth: 1
        color: Tokens.palette.border
      }

      Item { Layout.preferredWidth: root.modifiedColumnWidth }
    }

    StyledListView {
      id: listView
      anchors.fill: parent

      model: root.dirModel

      delegate: Item {
        id: fileRow
        required property var modelData
        required property int index
        width: ListView.view.width
        height: fileRowContainer.height

        activeFocusOnTab: true
        
        function changePath() {
          if (fileRow.modelData.isDir)
            root.dirModel.path = `${root.dirModel.path}/${fileRow.modelData.name}`;
        }

        Keys.onEnterPressed: changePath()
        Keys.onReturnPressed: changePath()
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

          Item { implicitWidth: 1 }

          StyledText {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 60
            text: fileRow.modelData.isDir ? "" : Files.formatSize(fileRow.modelData.size)
            font.pixelSize: 14
            activeFocusOnTab: false
          }

          Item { implicitWidth: 1 }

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
          color: fileRow.activeFocus ? Tokens.palette.focus : hover.hovered ? Tokens.palette.hover : 'transparent'
          activeFocusOnTab: false
        }

        HoverHandler {
          id: hover
        }

        TapHandler {
          onTapped: fileRow.forceActiveFocus(true)
          onDoubleTapped: fileRow.changePath()
        }

        TapHandler {
          acceptedButtons: Qt.RightButton
          onTapped: (eventPoint, button) => {
            ContextMenu.open(eventPoint.globalPosition.x, eventPoint.globalPosition.y)
          }
        }
      }
    }
  }
}