import QtQuick
import QtQuick.Layouts

import qs.components
import qs.modules.bar.state

ColumnLayout {
  id: root

  required property PopoutState popoutState

  Layout.fillWidth: true
  Layout.fillHeight: true

  spacing: 20

  ColumnLayout {
    Layout.fillWidth: true

    StyledText {
      text: "SYSTEM TRAY"
      color: '#8e8e8e'
      font.pixelSize: 12
      activeFocusOnTab: false
    }
  }
}