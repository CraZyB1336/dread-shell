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
  property int contextIndex: -1

  Layout.fillWidth: true
  Layout.fillHeight: true

  spacing: 0

  FilesContextMenu {
    id: contextMenu
    dirModel: root.dirModel
  }

  Connections {
    target: ContextMenu
    function onActiveChanged() {
      if (!ContextMenu.active) root.contextIndex = -1;
    }
  }

  RowLayout {
    Layout.fillWidth: true

    Item { implicitWidth: Tokens.layout.pad4XS }

    StyledText {
      Layout.alignment: Qt.AlignVCenter
      Layout.fillWidth: true
      text: "Name"
      font.pixelSize: Tokens.layout.fontSM
      color: Tokens.palette.textTertiary
    }

    Item { implicitWidth: Tokens.layout.borderWidth }

    StyledText {
      Layout.alignment: Qt.AlignVCenter
      Layout.preferredWidth: Tokens.layout.sizeColumnWidth
      text: "Size"
      font.pixelSize: Tokens.layout.fontSM
      color: Tokens.palette.textTertiary
    }

    Item { implicitWidth: Tokens.layout.borderWidth }

    StyledText {
      Layout.alignment: Qt.AlignVCenter
      Layout.preferredWidth: Tokens.layout.modifiedColumnWidth
      text: "Modified"
      font.pixelSize: Tokens.layout.fontSM
      color: Tokens.palette.textTertiary
    }
  }

  Rectangle {
    Layout.fillWidth: true
    implicitHeight: Tokens.layout.borderWidth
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
        implicitWidth: Tokens.layout.borderWidth
        color: Tokens.palette.border
      }

      Item { Layout.preferredWidth: Tokens.layout.sizeColumnWidth }

      Rectangle {
        Layout.fillHeight: true
        implicitWidth: Tokens.layout.borderWidth
        color: Tokens.palette.border
      }

      Item { Layout.preferredWidth: Tokens.layout.modifiedColumnWidth }
    }

    StyledListView {
      id: listView
      anchors.fill: parent

      model: root.dirModel

      delegate: Item {
        id: fileRow
        required property var modelData
        required property int index
        readonly property bool contextSelected: root.contextIndex === index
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

        onActiveFocusChanged: {
          listView.ensureIndexVisible(index);
        }

        RowLayout {
          id: fileRowContainer
          width: parent.width
          height: implicitHeight + Tokens.layout.pad2XS

          activeFocusOnTab: false

          Item { implicitWidth: Tokens.layout.pad4XS }

          Item {
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: Tokens.layout.iconBase
            implicitWidth: Tokens.layout.iconBase

            StyledIcon {
              id: icon
              asynchronous: true
              size: Tokens.layout.iconBase
              source: Quickshell.iconPath(fileRow.modelData.iconName, "app")
              activeFocusOnTab: false
            }
          }

          StyledText {
            Layout.alignment: Qt.AlignVCenter
            Layout.fillWidth: true
            text: fileRow.modelData.name
            font.pixelSize: Tokens.layout.fontSM
            elide: Text.ElideRight
            activeFocusOnTab: false
          }

          Item { implicitWidth: Tokens.layout.borderWidth }

          StyledText {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: Tokens.layout.sizeColumnWidth
            text: fileRow.modelData.isDir ? "" : Files.formatSize(fileRow.modelData.size)
            font.pixelSize: Tokens.layout.fontSM
            activeFocusOnTab: false
          }

          Item { implicitWidth: Tokens.layout.borderWidth }

          StyledText {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: Tokens.layout.modifiedColumnWidth
            text: Qt.formatDateTime(fileRow.modelData.modified, "dd.MM.yy")
            font.pixelSize: Tokens.layout.fontSM
            activeFocusOnTab: false
          }
        }

        Rectangle {
          anchors.fill: parent
          radius: Tokens.layout.radius3XS
          color: fileRow.activeFocus || fileRow.contextSelected ? Tokens.palette.focus : hover.hovered ? Tokens.palette.hover : 'transparent'
          activeFocusOnTab: false
        }

        HoverHandler {
          id: hover
          enabled: !ContextMenu.active
          cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
          enabled: !ContextMenu.active
          onTapped: fileRow.forceActiveFocus(true)
          onDoubleTapped: fileRow.changePath()
        }

        TapHandler {
          id: rightClick
          acceptedButtons: Qt.RightButton
          onPressedChanged: {
            root.contextIndex = fileRow.index;
            contextMenu.targetData = fileRow.modelData;
            ContextMenu.open(contextMenu, rightClick.point.scenePosition.x, rightClick.point.scenePosition.y)
          }
        }
      }
    }
  }
}