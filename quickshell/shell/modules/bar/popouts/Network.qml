pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking as QSNetwork

import qs.services
import qs.components

FocusScope {
  id: root

  property string selectedNetwork: ""
  property var selectedModelData: null
  property real revealWidth: implicitWidth
  readonly property real columnWidth: 280
  readonly property bool hasSelectedModelData: selectedModelData !== null
  readonly property bool isScanning: Network.foundWifiNetworks.length === 0 && Network.wifiDevice.scannerEnabled

  anchors.top: parent.top

  implicitHeight: Network.wifiDevice ? 300 : connectedColumn.implicitHeight
  implicitWidth: selectedModelData === null ? columnWidth : (columnWidth * 2 + container.spacing * 2 + divider.width)

  Component.onCompleted: Network.scannerOn()
  Component.onDestruction: Network.scannerOff()

  Behavior on revealWidth { Anim {} }

  RowLayout {
    id: container
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    width: root.revealWidth
    spacing: 20

    ColumnLayout {
      Layout.fillHeight: true
      implicitWidth: root.columnWidth

      spacing: 20

      Column {
        id: connectedColumn
        Layout.preferredWidth: root.columnWidth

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
          text: "WI-FI NETWORKS"
          color: '#8e8e8e'
          font.pixelSize: 12
          activeFocusOnTab: false
        }

        StyledText {
          visible: root.isScanning
          text: "Scanning..."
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
      
    Rectangle {
      id: divider
      visible: root.revealWidth > root.columnWidth
      Layout.fillHeight: true
      implicitWidth: 1
      color: "#424242"
    }

    ColumnLayout {
      visible: root.hasSelectedModelData || root.revealWidth > root.columnWidth
      Layout.fillHeight: true
      Layout.preferredWidth: root.columnWidth

      spacing: 8

      Repeater {
        model: ["name", "state", "known", "signalStrength", "security"]

        delegate: Row {
          required property var modelData

          id: fieldRow
          spacing: 4
          StyledText {
            text: `${fieldRow.modelData} :`
            color: "#8e8e8e"
            font.pixelSize: 16
          }

          StyledText {
            text: {
              if (fieldRow.modelData === "state") return QSNetwork.ConnectionState.toString(root.selectedModelData["state"]);
              if (fieldRow.modelData === "security") return QSNetwork.WifiSecurityType.toString(root.selectedModelData["security"]);
              return root.selectedModelData[fieldRow.modelData];
            }
            color: "#8e8e8e"
            font.pixelSize: 16
            font.italic: true
          }
        }
      }

      Item {
        Layout.fillHeight: true
      }

      RowLayout {
        Layout.fillWidth: true

        StyledButtonAlt {
          text: "CLOSE"
          buttonText.font.italic: true
          buttonText.font.pixelSize: 12
          buttonText.color: activeFocus ? "#ffffff" : "#424242"

          Behavior on buttonText.color { ColorAnim {} }

          onClicked: root.selectedModelData = null
        }

        Item {
          Layout.fillWidth: true
          implicitHeight: 0
        }

        StyledButton {
          text: "FORGET"
          buttonText.font.pixelSize: 12

          onClicked: { root.selectedModelData.forget(); root.selectedModelData = null; }
        }
      }
    }
  }

  // Big component (Potential TODO: cleanup?)
  component NetworkItem: ColumnLayout {
    id: networkColumn

    required property var modelData
    property real strength: modelData?.signalStrength ?? 0.0
    property string name: modelData?.name ?? ""
    property string connState: Network.getNetworkState(modelData?.state ?? QSNetwork.ConnectionState.Unknown)
    property bool showActions
    readonly property Item itemRow: networkItem

    signal showActionRequested()

    onShowActionsChanged: actionsWrapper.askPassword = false

    Item {
      id: networkItem
      implicitHeight: networkItemRow.implicitHeight + 8 // TODO config tokens whatever
      Layout.fillWidth: true

      activeFocusOnTab: true

      Keys.onReturnPressed: networkColumn.showActionRequested()
      Keys.onEnterPressed: networkColumn.showActionRequested()
      Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
      Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
      
      Row {
        id: networkItemRow
        spacing: 12
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 8
        anchors.rightMargin: 8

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
        cursorShape: Qt.PointingHandCursor
      }

      TapHandler {
        onTapped: networkColumn.showActionRequested()
      }

      Rectangle {
        anchors.fill: parent
        color: networkItem.activeFocus ? '#1affffff' : 'transparent'
        radius: 4

        Behavior on color { ColorAnim {} }
      }
    }

    Item {
      id: actionsWrapper
      Layout.fillWidth: true
      implicitHeight: networkColumn.showActions ? actions.implicitHeight : 0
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
          // TODO
        }
      }

      ColumnLayout {
        id: actions
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 8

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

          StyledButtonAlt {
            text: "PROPERTIES"
            buttonText.font.italic: true
            buttonText.font.pixelSize: 12
            buttonText.color: activeFocus ? "#ffffff" : "#424242"

            Behavior on buttonText.color { ColorAnim {} }

            onClicked: {
              if (root.selectedModelData === networkColumn.modelData) root.selectedModelData = null;
              else root.selectedModelData = networkColumn.modelData;
            }
          }

          Item {
            Layout.fillWidth: true
            implicitHeight: 0
          }

          StyledButton {
            text: Network.getNetworkState(actionsWrapper.netState).toUpperCase()
            disabled: actionsWrapper.netState === QSNetwork.ConnectionState.Connecting
                      || actionsWrapper.netState === QSNetwork.ConnectionState.Disconnecting

            onClicked: networkColumn.modelData?.connected 
                      ? networkColumn.modelData.disconnect()
                      : actionsWrapper.requestConnection()

            Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
            Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)

            buttonText.font.pixelSize: 12
          }
        }
      }
    }
  }
}