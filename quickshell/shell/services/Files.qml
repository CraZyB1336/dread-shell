pragma Singleton

import QtQuick
import Quickshell
import Dread.Directory

Singleton {
  id: root

  property string globalPath: "~"
  property string folderRequest: ""
  property string selectName: ""
  property var queue: []
  property var current: null
  property var multiSelect: current?.multiple ?? true
  readonly property bool pickDirs: current?.directory ?? false
  readonly property bool isSaving: current?.kind === "save" ?? false

  signal explorerRequested()
  signal pickerRequested()
  signal pickerFinished()

  signal filePickedAtSaving(file: string)

  function showExplorer(path: string, name: string) {
    folderRequest = path;
    selectName = name;
    explorerRequested();
  }

  function next() {
    if (current !== null || queue.length === 0) return;
    current = queue.shift();
    pickerRequested();
  }

  function accept(paths: list<string>) {
    if (current === null) return;

    FileChooserPortal.accept(current.handle, paths);
    current = null;
    pickerFinished();
    next();
  }

  function cancel() {
    if (current === null) return;
    FileChooserPortal.cancel(current.handle);
    current = null;
    pickerFinished();
    next();
  }

  Connections {
    target: FileManager1
    function onShowFolderRequested(path) { root.showExplorer(path, ""); }
    function onShowItemRequested(folder, name) { root.showExplorer(folder, name); }
  }

  Connections {
    target: FileChooserPortal
    function onOpenRequested(handle, title, folder, multiple, directory, acceptLabel) {
      root.queue.push({ kind: "open", handle, title, folder, multiple, directory, acceptLabel });
      root.next();
    }

    function onSaveRequested(handle, title, folder, name, acceptLabel) {
      root.queue.push({ kind: "save", handle, title, folder, name, acceptLabel });
      root.next();
    }
    function onClosed(handle) {
      root.queue = root.queue.filter(r => r.handle !== handle);
      if (root.current?.handle === handle) {
        root.current = null;
        root.next();
      }
    }
  }

  function formatSize(size: int): string {
    if (!(size > 0)) return "0B";

    const units = ["B", "KB", "MB", "GB", "TB", "PB"];

    let unit = 0;
    let value = size;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }

    const text = unit === 0 ? String(value) : value.toFixed(value < 10 ? 1 : 0);
    if (text === "1024" && unit < units.length - 1) return `1.0 ${units[unit + 1]}`;

    return `${text} ${units[unit]}`;
  }
}