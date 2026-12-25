import QtQuick
import QtQuick.Layouts

import qs.components
import qs.modules.bar.state

FocusScope {
  id: root

  required property PopoutState popoutState

  implicitHeight: container.height
  implicitWidth: (144 + 8 * 2 ) * 4 + 3 * 8

  activeFocusOnTab: false

  Component.onCompleted: searchBar.fieldText.forceActiveFocus(true)

  ColumnLayout {
    id: container
    anchors.left: parent.left
    anchors.right: parent.right

    spacing: 12

    StyledField {
      id: searchBar
      Layout.fillWidth: true
      Layout.maximumWidth: root.implicitWidth
      placeholder: "Search - System Tray, Widgets, Applications ..."
      iconEnabled: true
      iconPath: "search"
    }

    DefaultLibrary {
      popoutState: root.popoutState
    }
  }
}