pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

import qs.components
import qs.modules.bar.state
import qs.services
import qs.config

StyledFlickable {
  id: root

  required property PopoutState popoutState

  showScrollBar: contentHeight > height
  contentHeight: container.implicitHeight
  
  ColumnLayout {
    id: container
    spacing: 20

    Repeater {
      model: AppEntries.allItems

      delegate: Column {
        id: columnContainer
        required property var modelData

        StyledText {
          text: columnContainer.modelData.title
          color: Tokens.palette.textSecondary
          font.pixelSize: 12
          activeFocusOnTab: false
        }

        GridLayout {
          columns: 4
          rowSpacing: 8
          columnSpacing: 4
          
          Repeater {
            model: columnContainer.modelData.items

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
      }
    }
  }
}
