import QtQuick
import QtQuick.Layouts
import Dread.Directory

import qs.services
import qs.config

FocusScope {
  id: root

  implicitHeight: Tokens.layout.fileExplorerHeight
  implicitWidth: Tokens.layout.fileExplorerWidth

  DirectoryModel {
    id: dir
    path: "~"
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
  }
}