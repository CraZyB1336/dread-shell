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

  Layout.fillWidth: true
  Layout.fillHeight: true

  spacing: 0

  FilesContextMenu {
    id: contextMenu
    dirModel: root.dirModel
  }

  function revealPending() {
    const name = Files.selectName;
    if (name === "" || root.dirModel.loading) return;
    Files.selectName = "";

    const row = root.dirModel.indexOfName(name);
    if (row < 0) return;
    root.dirModel.selectOnly(row);
    listView.positionViewAtIndex(row, ListView.Center);
    listView.itemAtIndex(row)?.forceActiveFocus(true);
  }

  Connections {
    target: root.dirModel
    function onLoaded() { root.revealPending(); }
  }

  Connections {
    target: Files
    function onExplorerRequested() { Qt.callLater(root.revealPending); }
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
        readonly property string fullPath: `${root.dirModel.path}/${fileRow.modelData.name}`
        readonly property bool isSelected: modelData.selected
        readonly property bool choosable: {
          if (Files.current == null) return true;
          if (Files.pickDirs && modelData.isDir) return true;
          if (!Files.pickDirs && !modelData.isDir) return true;
          return false;
        }
        width: ListView.view.width
        height: fileRowContainer.height

        activeFocusOnTab: true
        
        function changePath() {
          if (fileRow.modelData.isDir)
            root.dirModel.path = fullPath;
        }

        Keys.onEnterPressed: changePath()
        Keys.onReturnPressed: changePath()
        Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
        Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)

        onActiveFocusChanged: {
          listView.ensureIndexVisible(index);
        }

        opacity: choosable ? 1.0 : 0.5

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
          topLeftRadius: fileRow.isSelected && fileRow.modelData.selectedAbove ? 0 : Tokens.layout.radius3XS
          topRightRadius: topLeftRadius
          bottomLeftRadius: fileRow.isSelected && fileRow.modelData.selectedBelow ? 0 : Tokens.layout.radius3XS
          bottomRightRadius: bottomLeftRadius
          color: {
            if (fileRow.isSelected) return Tokens.palette.active;
            if (fileRow.activeFocus) return Tokens.palette.focus;
            if (hover.hovered) return Tokens.palette.hover;
            return "transparent";
          }
          activeFocusOnTab: false

          Behavior on color { ColorAnim {} }
        }

        HoverHandler {
          id: hover
          enabled: !ContextMenu.active
          cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
          enabled: !ContextMenu.active && fileRow.choosable
          onTapped: {
            if (Files.isSaving) {
              if (!fileRow.modelData.isDir) Files.filePickedAtSaving(fileRow.modelData.name);
              return;
            }

            fileRow.forceActiveFocus(true);
            const mouse = point.modifiers;
            if (!Files.multiSelect) root.dirModel.selectOnly(fileRow.index);
            else if (mouse & Qt.ShiftModifier) root.dirModel.extendSelection(fileRow.index);
            else if (mouse & Qt.ControlModifier) root.dirModel.toggleSelected(fileRow.index);
            else root.dirModel.selectOnly(fileRow.index);
          }
          onDoubleTapped: fileRow.changePath()
        }

        TapHandler {
          id: rightClick
          enabled: fileRow.choosable
          acceptedButtons: Qt.RightButton
          onPressedChanged: {
            if (!pressed) return;
            if (!fileRow.isSelected) root.dirModel.selectOnly(fileRow.index);
            ContextMenu.open(contextMenu, rightClick.point.scenePosition.x, rightClick.point.scenePosition.y)
          }
        }
      }
    }
  }
}