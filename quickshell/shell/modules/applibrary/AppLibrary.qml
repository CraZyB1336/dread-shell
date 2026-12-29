pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

import qs.components
import qs.modules.bar.state
import qs.services
import qs.config

FocusScope {
  id: root

  required property PopoutState popoutState
  readonly property bool searchActive: searchBar.text.length > 1

  implicitHeight: Math.min(container.height, Tokens.layout.appLibraryHeight)
  implicitWidth: (Tokens.layout.appIconTextWidth + Tokens.layout.pad2XS * 2 ) * 4 + Tokens.layout.spacing2XS * 3

  activeFocusOnTab: false

  Component.onCompleted: searchBar.fieldText.forceActiveFocus(true)

  ColumnLayout {
    id: container
    anchors.left: parent.left
    anchors.right: parent.right

    spacing: Tokens.layout.spacingXS

    StyledField {
      id: searchBar
      Layout.fillWidth: true
      placeholder: "Search - System Tray, Widgets, Applications ..."
      iconEnabled: true
      iconPath: "search"

      onTextChanged: AppEntries.queryItems(text)
      fieldText.onAccepted: {
        const next = searchBar.fieldText.nextItemInFocusChain() as AppIconText;
        if (next) next.open();
      }
    }

    Item {
      readonly property real searchItemHeight: {
        // Workaround to not get lint! And to not get warning
        if (!searchContent.loaded || searchContent.item === null) return -1;
        const content = searchContent.item as Item;
        return content.implicitHeight;
      }
      Layout.fillWidth: true
      Layout.preferredHeight: root.searchActive ? searchItemHeight : Tokens.layout.appLibraryDefaultHeight

      Content {
        shown: !root.searchActive
        height: parent.height
        width: parent.width
        sourceComponent: DefaultLibrary {
          popoutState: root.popoutState
        }
      }

      Content {
        id: searchContent
        shown: root.searchActive
        width: parent.width
        sourceComponent: SearchLibrary {
          id: searchContentReal
          popoutState: root.popoutState
        }
      }
    }
  }

  component Content: Loader {
    id: defaultLoader
    required property bool shown

    active: false
    opacity: 0
    enabled: shown

    states: State {
      name: "active"
      when: defaultLoader.shown

      PropertyChanges {
        defaultLoader.active: true
        defaultLoader.opacity: 1
      }
    }

    transitions: [
      Transition {
        from: ""
        to: "active"

        SequentialAnimation {
          PropertyAction { property: "active" }
          Anim { property: "opacity" }
        }
      },
      Transition {
        from: "active"
        to: ""

        SequentialAnimation {
          Anim { property: "opacity" }
          PropertyAction { property: "active" }
        }
      }
    ]
  }
}