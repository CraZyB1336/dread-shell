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

  implicitHeight: Network.wifiDevice ? 300 : connectedColumn.implicitHeight
  implicitWidth: 280

  Component.onCompleted: Network.scannerOn()
  Component.onDestruction: Network.scannerOff()

  property string selectedNetwork: ""

  ColumnLayout {
    id: container
    anchors.fill: parent

    spacing: 32

    Column {
      id: connectedColumn
      Layout.fillWidth: true

      spacing: 8

      StyledText {
        text: Network.connectedDevice ? `CONNECTED ${Network.connectedDevice.type === QSNetwork.DeviceType.Wifi ? "WI-FI" : "ETHERNET"}` : "NO INTERNET CONNECTION"
        color: '#8e8e8e'
        font.pixelSize: 12
        activeFocusOnTab: false
      }

      NetworkItem {
        modelData: Network.connectedWifiNetwork
        width: connectedColumn.width
        visible: Network.connectedDevice?.type === QSNetwork.DeviceType.Wifi ?? false
        showActions: root.selectedNetwork === `${name}-connected`
        onShowActionRequested: {
          const key = `${name}-connected`;
          if (root.selectedNetwork === key) root.selectedNetwork = "";
          else root.selectedNetwork = key;
        }
      }
    }

    ColumnLayout {
      visible: Network.wifiDevice ?? false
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
          spacing: 12

          Repeater {
            model: ScriptModel {
              values: Network.foundWifiNetworks
            }

            delegate: NetworkItem {
              required property int index

              showActions: root.selectedNetwork === `${name}-${index}`

              Layout.fillWidth: true

              itemRow.onActiveFocusChanged: if (itemRow.activeFocus) flickable.ensureVisible(itemRow)
              onHeightChanged: if (itemRow.activeFocus) flickable.ensureVisible(this)
              onShowActionRequested: {
                const key = `${name}-${index}`;
                if (root.selectedNetwork === key) root.selectedNetwork = "";
                else root.selectedNetwork = key;
              }
            }
          }
        }
      }
    }
  }

  component NetworkItem: ColumnLayout {
    id: networkColumn

    required property var modelData
    property real strength: modelData?.signalStrength ?? 0.0
    property string name: modelData?.name ?? ""
    property string connState: Network.getNetworkState(modelData?.state ?? QSNetwork.ConnectionState.Unknown)
    property bool showActions
    readonly property Item itemRow: networkItem

    signal showActionRequested()

    Item {
      id: networkItem
      implicitHeight: networkItemRow.implicitHeight
      Layout.fillWidth: true

      activeFocusOnTab: true

      Keys.onReturnPressed: networkColumn.showActionRequested()
      Keys.onEnterPressed: networkColumn.showActionRequested()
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
          source: Network.getNetworkIcon(networkColumn.strength)
          fillMode: Image.PreserveAspectFit
          sourceSize.height: 16
        }

        StyledText {
          id: ssid
          anchors.verticalCenter: parent.verticalCenter
          text: networkColumn.name
          font.pixelSize: 16
        }
      }

      HoverHandler {
        id: networkItemHover
        onHoveredChanged: {
          if (hovered) networkItem.forceActiveFocus(true);
          else networkItem.focus = false;
        }
      }

      TapHandler {
        onTapped: networkColumn.showActionRequested()
      }
    }

    Item {
      id: actionsWrapper
      Layout.fillWidth: true
      implicitHeight: networkColumn.showActions ? actions.implicitHeight + 12 : 0
      visible: implicitHeight > 0
      clip: true

      activeFocusOnTab: false

      Behavior on implicitHeight { Anim {} }

      property int netState: networkColumn.modelData?.state ?? QSNetwork.ConnectionState.Unknown
      property bool askPassword: false

      function requestConnection() {
        if (askPassword) {
          submitPasswordConnection();
          return;
        }
        if (!networkColumn.modelData) return;

        if (networkColumn.modelData.known) networkColumn.modelData.connect();
        else if (Network.isWifiOpen(networkColumn.modelData)) networkColumn.modelData.connect(); // Need to provide warning (Modal?)
        else if (Network.isWifiPsk(networkColumn.modelData)) askPassword = true;
      }

      function submitPasswordConnection() {
        networkColumn.modelData.connectWithPsk(passwordField.text);
      }

      Connections {
        target: networkColumn.modelData
        function onConnectionFailed(reason) {
          
        }
      }

      ColumnLayout {
        id: actions
        anchors.left: parent.left
        anchors.right: parent.right      
        anchors.bottom: parent.bottom

        StyledField {
          id: passwordField
          visible: actionsWrapper.askPassword
          Layout.fillWidth: true
          placeholder: "Password"
          fieldText.echoMode: TextInput.Password
          fieldText.onAccepted: actionsWrapper.submitPasswordConnection()
        }

        RowLayout {
          Layout.fillWidth: true
          Item {
            Layout.fillWidth: true
            implicitHeight: 0
          }

          StyledButton {
            text: Network.getNetworkState(actionsWrapper.netState)
            disabled: actionsWrapper.netState === QSNetwork.ConnectionState.Connecting
                      || actionsWrapper.netState === QSNetwork.ConnectionState.Disconnecting

            onClicked: networkColumn.modelData?.connected 
                      ? networkColumn.modelData.disconnect()
                      : actionsWrapper.requestConnection()
          }
        }
      }
    }
  }
}