import QtQuick
import Dread.Directory

import qs.modules.contextmenu
import qs.services

ContextMenuEntry {
  id: root

  required property DirectoryModel dirModel

  ContextMenuEntry {
    id: openFolder
    text: "Open Folder"
    icon: "right"
    enabled: root.dirModel.selectionCount === 1 && root.dirModel.selectedDirCount === 1
    onTriggered: {
      if (enabled) root.dirModel.path = root.dirModel.selectedPaths()[0];
      ContextMenu.close();
    }
  }

  ContextMenuEntry {
    isSeparator: true
    enabled: openFolder.enabled
  }

  ContextMenuEntry {
    text: "Copy"
    enabled: root.dirModel.selectionCount > 0
  }

  // ContextMenuEntry {
  //   text: "Move to folder"
  //   icon: "move_tofolder"
  // }

  // ContextMenuEntry {
  //   text: "Rename"
  //   icon: "rename"
  // }

  // ContextMenuEntry { isSeparator: true }

  // ContextMenuEntry {
  //   text: "Delete"
  //   icon: "delete"
  // }
}