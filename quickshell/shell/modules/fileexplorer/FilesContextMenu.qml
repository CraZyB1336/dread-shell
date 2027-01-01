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
    icon: "copy"
    enabled: root.dirModel.selectionCount > 0
    onTriggered: {
      FileOperations.copy(root.dirModel.selectedPaths());
      ContextMenu.close();
    }
  }

  ContextMenuEntry {
    text: "Cut"
    icon: "cut"
    enabled: root.dirModel.selectionCount > 0
    onTriggered: {
      FileOperations.cut(root.dirModel.selectedPaths());
      ContextMenu.close();
    }
  }

  ContextMenuEntry {
    text: "Paste"
    icon: "paste"
    enabled: FileOperations.canPaste && !FileOperations.busy && root.dirModel.selectedDirCount === 0
    onTriggered: {
      FileOperations.paste(root.dirModel.path);
      ContextMenu.close();
    }
  }

  ContextMenuEntry {
    text: "Paste into Folder"
    icon: "paste"
    enabled: FileOperations.canPaste && !FileOperations.busy && root.dirModel.selectionCount === 1 && root.dirModel.selectedDirCount === 1
    onTriggered: {
      FileOperations.paste(root.dirModel.path);
      ContextMenu.close();
    }
  }

  ContextMenuEntry {
    isSeparator: true
    enabled: trash.enabled
  }

  ContextMenuEntry {
    id: trash
    text: "Move to Trash"
    icon: "delete"
    enabled: root.dirModel.selectionRemovable
    onTriggered: {
      root.dirModel.trashSelected();
      ContextMenu.close();
    }
  }

  ContextMenuEntry {
    id: trashFolder
    text: "Empty Trash"
    icon: "delete"
    enabled: root.dirModel.isTrash
    // onTriggered: { // Need to have a modal asking for confirmation.
      
    // }
  }
}