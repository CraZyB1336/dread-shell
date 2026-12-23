pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking as QSNetwork

import qs.services
import qs.components

FocusScope {
  id: root

  anchors.top: parent.top

  implicitHeight: Network.isWifiDevice ? 300 : connectedColumn.implicitHeight
  implicitWidth: 280

  Component.onCompleted: Network.scannerOn()
  Component.onDestruction: Network.scannerOff()

  ColumnLayout {
    id: container
    anchors.fill: parent

    spacing: 32

    Column {
      id: connectedColumn
      Layout.fillWidth: true

      spacing: 8

      StyledText {
        text: Network.connected ? `CONNECTED ${Network.isWifiDevice ? "Wi-Fi" : "Ethernet"}` : "NO INTERNET CONNECTION"
        color: '#8e8e8e'
        font.pixelSize: 12
        activeFocusOnTab: false
      }

      NetworkItem {
        width: connectedColumn.width
        visible: Network.connected
        strength: Network.connectedWifiStrength
        name: Network.connectedWifiName
      }
    }

    ColumnLayout {
      visible: Network.isWifiDevice
      Layout.fillWidth: true
      Layout.fillHeight: true

      spacing: 8

      StyledText {
        text: "OTHER NETWORKS"
        color: '#8e8e8e'
        font.pixelSize: 12
        activeFocusOnTab: false
      }

      StyledFlickable {
        id: flickable
        Layout.fillHeight: true
        Layout.fillWidth: true

        showScrollBar: contentHeight > height
        contentHeight: networksColumn.implicitHeight

        activeFocusOnTab: false

        function ensureVisible(item: Item) {
          scrollAnim.stop();

          const top = item.mapToItem(contentItem, 0, 0).y;
          const bottom = top + item.height;

          let target = contentY;
          if (top < contentY) target = top;
          if (bottom > contentY + height) target = bottom - height;

          if (target !== contentY) {
            scrollAnim.to = target;
            scrollAnim.start();
          }
        }

        Anim {
          id: scrollAnim
          duration: 150
          target: flickable
          property: "contentY"
        }

        ColumnLayout {
          id: networksColumn
          width: flickable.width
          spacing: 8

          Repeater {
            model: ScriptModel {
              values: Network.foundWifiNetworks
            }

            delegate: NetworkItem {
              id: delegateItem
              required property QSNetwork.WifiNetwork modelData

              name: modelData?.name ?? ""
              strength: modelData?.signalStrength ?? 0.0

              Layout.fillWidth: true

              onActiveFocusChanged: if (activeFocus) flickable.ensureVisible(delegateItem)
            }
          }
        }
      }
    }
  }

  component NetworkItem: Item {
    id: networkItem
    required property real strength
    required property string name

    implicitHeight: networkItemRow.implicitHeight
    implicitWidth: networkItemRow.implicitWidth

    activeFocusOnTab: true

    Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
    Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)

    opacity: activeFocus ? 0.5 : 1.0

    Behavior on opacity { Anim {} }
    
    Row {
      id: networkItemRow
      spacing: 12

      Image {
        id: icon
        anchors.verticalCenter: parent.verticalCenter
        source: Network.getNetworkIcon(networkItem.strength)
        fillMode: Image.PreserveAspectFit
        sourceSize.height: 16
      }

      StyledText {
        id: ssid
        anchors.verticalCenter: parent.verticalCenter
        text: networkItem.name
        font.pixelSize: 16
      }
    }

    HoverHandler {
      id: networkItemHover
      onHoveredChanged: {
        if (hovered) networkItem.forceActiveFocus(true)
        else networkItem.focus = false
      }
    }
  }
}