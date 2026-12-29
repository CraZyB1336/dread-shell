import QtQuick
import Dread.Directory

import qs.modules.contextmenu
import qs.services

ContextMenuEntry {
  id: root

  required property DirectoryModel dirModel
  property var targetData: null

  ContextMenuEntry {
    text: "Open"
    icon: "right"
    enabled: root.targetData.isDir
    onTriggered: {
      if (root.targetData === null || !root.targetData.isDir) return;
      root.dirModel.path = `${root.dirModel.path}/${root.targetData.name}`;
      ContextMenu.close();
    }
  }

  ContextMenuEntry { isSeparator: true }

  ContextMenuEntry {
    text: "Move to folder"
    icon: "move_tofolder"
  }

  ContextMenuEntry {
    text: "Rename"
    icon: "rename"
  }

  ContextMenuEntry { isSeparator: true }

  ContextMenuEntry {
    text: "Delete"
    icon: "delete"
  }
}