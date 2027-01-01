import QtQuick
import QtQuick.Layouts
import Dread.Directory

import qs.services
import qs.config

FocusScope {
  id: root

  implicitHeight: Tokens.layout.fileExplorerHeight
  implicitWidth: Tokens.layout.fileExplorerWidth

  readonly property var fileRequest: Files.current

  Component.onCompleted: dir.path = fileRequest?.folder || Files.folderRequest || Files.globalPath
  Component.onDestruction: if (fileRequest !== null) Files.cancel()

  DirectoryModel {
    id: dir
    onPathChanged: Files.globalPath = path
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: Tokens.layout.spacingXS

    FilesBar {
      dirModel: dir
    }

    FilesView {
      dirModel: dir
    }

    FilesPicker {
      dirModel: dir
    }
  }
}