import QtQuick
import QtQuick.Layouts

FocusScope {
  id: root

  implicitHeight: 400
  implicitWidth: 800

  ColumnLayout {
    anchors.fill: parent

    FilesBar {}

    FilesView {}
  }
}