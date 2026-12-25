pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

import qs.components
import qs.modules.bar.state
import qs.daemons

ColumnLayout {
  id: root

  required property PopoutState popoutState

  Layout.fillWidth: true
  Layout.fillHeight: true

  spacing: 20

  ColumnLayout {
    Layout.fillWidth: true

    spacing: 40

    Repeater {
      model: AppEntries.allItems

      delegate: Column {
        id: columnContainer
        required property var modelData

        StyledText {
          text: columnContainer.modelData.title
          color: '#8e8e8e'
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