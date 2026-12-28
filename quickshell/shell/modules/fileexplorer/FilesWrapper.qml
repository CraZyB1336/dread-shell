import QtQuick
import QtQuick.Layouts
import Dread.Directory

import qs.services

FocusScope {
  id: root

  implicitHeight: 400
  implicitWidth: 800

  DirectoryModel {
    id: dir
    path: "~"
    onPathChanged: Files.globalPath = path
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: 12

    FilesBar {
      dirModel: dir
    }

    FilesView {
      dirModel: dir
    }
  }
}