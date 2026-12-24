import QtQuick
import QtQuick.Layouts

import qs.components

FocusScope {
  id: root

  implicitHeight: 320
  implicitWidth: 560

  activeFocusOnTab: false

  Component.onCompleted: searchBar.fieldText.forceActiveFocus(true)

  ColumnLayout {
    id: container
    anchors.fill: parent

    StyledField {
      id: searchBar
      Layout.fillWidth: true
      placeholder: "Search..."
    }

    Item {
      Layout.fillHeight: true
    }
  }
}