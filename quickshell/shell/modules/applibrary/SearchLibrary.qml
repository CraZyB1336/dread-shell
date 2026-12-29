pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

import qs.components
import qs.modules.bar.state
import qs.services
import qs.config

ColumnLayout {
  id: root
  required property PopoutState popoutState
  readonly property var queryResults: AppEntries.queryResultItems

  StyledText {
    text: "SEARCH RESULTS"
    color: Tokens.palette.textSecondary
    font.pixelSize: Tokens.layout.fontXS
    activeFocusOnTab: false
  }

  GridLayout {
    columns: Tokens.layout.appLibraryColumns
    rowSpacing: Tokens.layout.spacing2XS
    columnSpacing: Tokens.layout.spacing3XS

    Repeater {
      model: root.queryResults

      delegate: AppIconText {
        required property var modelData
        text: modelData.text
        source: modelData.icon
        onOpen: modelData.action({
          popout: root.popoutState
        })
      }
    }
  }

  StyledText {
    visible: root.queryResults.length === 0
    text: "Could not find anything related to your query"
    color: Tokens.palette.textSecondary
  }
}