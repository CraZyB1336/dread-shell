//@ pragma IconTheme Papirus-Dark
// Temporary test window for DirectoryModel.
import QtQuick
import Quickshell
import Quickshell.Widgets
import Dread.Directory

ShellRoot {
  FloatingWindow {
    id: window

    title: "Dread: DirectoryModel test"
    implicitWidth: 560
    implicitHeight: 680
    color: "#1e1e2e"

    DirectoryModel {
      id: folder

      path: "~"
    }

    function formatSize(bytes: real): string {
      const units = ["B", "KB", "MB", "GB", "TB"];
      let i = 0;
      while (bytes >= 1024 && i < units.length - 1) { bytes /= 1024; i++; }
      return `${i === 0 ? bytes : bytes.toFixed(1)} ${units[i]}`;
    }

    Text {
      id: header

      anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
      color: "#cdd6f4"
      font.pixelSize: 15
      elide: Text.ElideMiddle
      text: folder.loading ? "loading..." : folder.error !== "" ? `${folder.path}: ${folder.error}` : `${folder.path}  (${folder.count} items)`
    }

    ListView {
      id: list

      anchors { left: parent.left; right: parent.right; top: header.bottom; bottom: parent.bottom; margins: 8 }
      clip: true
      focus: true
      model: folder
      highlight: Rectangle { color: "#313244"; radius: 6 }
      highlightMoveDuration: 0

      Keys.onReturnPressed: if (currentItem) currentItem.open()
      Keys.onPressed: event => {
        if (event.key === Qt.Key_Backspace && folder.parentPath !== "") folder.path = folder.parentPath;
      }

      delegate: Item {
        id: row

        required property int index
        required property string name
        required property string path
        required property string iconName
        required property string genericIconName
        required property bool isDir
        required property real size // real, not int: int is 32-bit and overflows past 2 GB

        function open(): void {
          if (row.isDir) folder.path = row.path;
        }

        width: ListView.view.width
        height: 34

        IconImage {
          id: icon

          anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
          implicitSize: 22
          source: Quickshell.iconPath(row.iconName, true) || Quickshell.iconPath(row.genericIconName, true)
              || Quickshell.iconPath(row.isDir ? "folder" : "text-x-generic")
        }

        Text {
          anchors { left: icon.right; leftMargin: 10; right: sizeText.left; verticalCenter: parent.verticalCenter }
          color: "#cdd6f4"
          elide: Text.ElideRight
          text: row.name
        }

        Text {
          id: sizeText

          anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
          color: "#7f849c"
          text: row.isDir ? "" : window.formatSize(row.size)
        }

        MouseArea {
          anchors.fill: parent
          onClicked: list.currentIndex = row.index
          onDoubleClicked: row.open()
        }
      }
    }
  }
}