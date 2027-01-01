import QtQuick
import QtQuick.Layouts
import Dread.Directory

import qs.components
import qs.services
import qs.config

RowLayout {
  id: root

  required property DirectoryModel dirModel

  visible: Files.current !== null

  function save() {
    const name = saveField.fieldText.text.trim();
    if (name === "" || name.includes("/")) return;

    const row = root.dirModel.indexOfName(name);
    if (row >= 0 && root.dirModel.isDirAt(row)) {
      root.dirModel.path = `${root.dirModel.path}/${name}`;
      saveField.fieldText.text = Files.current.name;
      return;
    }
    // TODO replacing another file

    const base = root.dirModel.path === "/" ? "" : root.dirModel.path;
    Files.accept([`${base}/${name}`]);
  }

  Item {
    visible: Files.isSaving
    Layout.fillWidth: true
  }

  StyledField {
    id: saveField
    visible: Files.isSaving
    Layout.fillWidth: true
    text: Files.current?.name ?? ""
    onVisibleChanged: if (visible) {
      const dot = text.lastIndexOf(".");
      fieldText.select(0, dot > 0 ? dot : text.length);
      fieldText.forceActiveFocus(true);
    }
    fieldText.onAccepted: root.save()

    StyledIconButton {
      id: refreshName
      anchors.verticalCenter: parent.verticalCenter
      anchors.right: parent.right
      visible: Files.current && Files.current.name !== saveField.fieldText.text
      backgroundEnabled: false
      iconSize: Tokens.layout.iconBase
      source: "reboot"
      onClicked: saveField.fieldText.text = Files.current.name
    }

    Connections {
      target: Files
      function onFilePickedAtSaving(file: string) {
        saveField.fieldText.text = file;
      }
    }
  }

  StyledButton {
    text: "Cancel"
    onClicked: Files.cancel()
  }

  StyledButton {
    disabled: !Files.isSaving && !Files.pickDirs && root.dirModel.selectedFileCount == 0
    text: Files.current?.acceptLabel || (Files.isSaving ? "Save" : Files.current?.directory ? "Select Folder" : "Open")
    onClicked: {
      if (Files.isSaving) {
        root.save();
        return;
      }
      if (Files.pickDirs) {
        const dirs = root.dirModel.selectedPaths(DirectoryModel.DirsOnly);
        Files.accept(dirs.length > 0 ? dirs : [root.dirModel.path]);
        return;
      }
      Files.accept(root.dirModel.selectedPaths(DirectoryModel.FilesOnly));
    }
  }
}