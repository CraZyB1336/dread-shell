import QtQuick
import QtQuick.Layouts
import Dread.Directory

import qs.components
import qs.config

RowLayout {
  id: root

  required property DirectoryModel dirModel

  Layout.fillWidth: true

  Connections {
    target: root.dirModel
    function onPathChanged() {
      pathField.pathText = root.dirModel.path;
    }
  }

  StyledIconButton {
    id: parentIcon
    source: "up"
    iconSize: Tokens.layout.iconBase
    onClicked: root.dirModel.path = root.dirModel.parentPath
  }

  Item {
    Layout.fillWidth: true
    implicitHeight: parentIcon.implicitHeight

    StyledField {
      id: pathField
      property string pathText: root.dirModel.path

      placeholder: pathText;
      implicitWidth: parent.width
      implicitHeight: parentIcon.implicitHeight
      fieldText.onActiveFocusChanged: {
        if (fieldText.activeFocus) fieldText.text = pathText;
        else {
          pathText = fieldText.text;
          fieldText.text = "";
        }
      }
      fieldText.onAccepted: root.dirModel.path = fieldText.text
    }
  }
}
