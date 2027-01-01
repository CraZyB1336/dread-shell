pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking as QSNetwork

import qs.services
import qs.components
import qs.config

FocusScope {
  id: root

  property string selectedNetwork: ""
  property var selectedModelData: null
  property real revealWidth: implicitWidth
  readonly property bool hasSelectedModelData: selectedModelData !== null
  readonly property bool isScanning: Network.foundWifiNetworks.length === 0 && Network.wifiDevice.scannerEnabled

  anchors.top: parent.top

  implicitHeight: Network.wifiDevice ? Tokens.layout.audioNetColumnWidth : connectedColumn.implicitHeight
  implicitWidth: selectedModelData === null ? Tokens.layout.audioNetColumnWidth : (Tokens.layout.audioNetColumnWidth * 2 + Tokens.layout.spacingLG * 2 + Tokens.layout.borderWidth)

  Component.onCompleted: Network.scannerOn()
  Component.onDestruction: Network.scannerOff()

  Behavior on revealWidth { Anim {} }

  RowLayout {
    id: container
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    width: root.revealWidth
    spacing: Tokens.layout.spacingLG

    ColumnLayout {
      Layout.fillHeight: true
      implicitWidth: Tokens.layout.audioNetColumnWidth

      spacing: Tokens.layout.spacingLG

      Column {
        id: connectedColumn
        Layout.preferredWidth: Tokens.layout.audioNetColumnWidth

        spacing: Tokens.layout.spacing2XS

        StyledText {
          text: Network.connectedDevice ? `CONNECTED ${Network.connectedDevice.type === QSNetwork.DeviceType.Wifi ? "WI-FI" : "ETHERNET"}` : "NO INTERNET CONNECTION"
          color: Tokens.palette.textSecondary
          font.pixelSize: Tokens.layout.fontXS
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

        spacing: Tokens.layout.spacing2XS

        StyledText {
          text: "WI-FI NETWORKS"
          color: Tokens.palette.textSecondary
          font.pixelSize: Tokens.layout.fontXS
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
      visible: root.revealWidth > Tokens.layout.audioNetColumnWidth
      Layout.fillHeight: true
      implicitWidth: Tokens.layout.borderWidth
      color: Tokens.palette.border
    }

    ColumnLayout {
      visible: root.hasSelectedModelData || root.revealWidth > Tokens.layout.audioNetColumnWidth
      Layout.fillHeight: true
      Layout.preferredWidth: Tokens.layout.audioNetColumnWidth

      spacing: Tokens.layout.spacing2XS

      Repeater {
        model: ["name", "state", "known", "signalStrength", "security"]

        delegate: Row {
          required property var modelData

          id: fieldRow
          spacing: Tokens.layout.spacing3XS
          StyledText {
            text: `${fieldRow.modelData} :`
            color: Tokens.palette.textSecondary
            font.pixelSize: Tokens.layout.fontBase
          }

          StyledText {
            text: {
              if (fieldRow.modelData === "state") return QSNetwork.ConnectionState.toString(root.selectedModelData["state"]);
              if (fieldRow.modelData === "security") return QSNetwork.WifiSecurityType.toString(root.selectedModelData["security"]);
              return root.selectedModelData[fieldRow.modelData];
            }
            color: Tokens.palette.textSecondary
            font.pixelSize: Tokens.layout.fontBase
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
          buttonText.font.pixelSize: Tokens.layout.fontXS
          buttonText.color: activeFocus ? Tokens.palette.textPrimary : Tokens.palette.textTertiary

          Behavior on buttonText.color { ColorAnim {} }

          onClicked: root.selectedModelData = null
        }

        Item {
          Layout.fillWidth: true
          implicitHeight: 1
        }

        StyledButton {
          text: "FORGET"
          buttonText.font.pixelSize: Tokens.layout.fontXS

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
      implicitHeight: networkItemRow.implicitHeight + Tokens.layout.pad2XS
      Layout.fillWidth: true

      activeFocusOnTab: true

      Keys.onReturnPressed: networkColumn.showActionRequested()
      Keys.onEnterPressed: networkColumn.showActionRequested()
      Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
      Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
      
      Row {
        id: networkItemRow
        spacing: Tokens.layout.spacingXS
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Tokens.layout.pad2XS
        anchors.rightMargin: Tokens.layout.pad2XS

        StyledIcon {
          id: icon
          anchors.verticalCenter: parent.verticalCenter
          source: Network.getNetworkIcon(networkColumn.strength)
        }

        StyledText {
          id: ssid
          anchors.verticalCenter: parent.verticalCenter
          text: networkColumn.name
          font.pixelSize: Tokens.layout.fontBase
        }
      }

      HoverHandler {
        id: hover
      }

      TapHandler {
        onTapped: networkColumn.showActionRequested()
      }

      Rectangle {
        anchors.fill: parent
        color: hover.hovered ? Tokens.palette.hover : networkItem.activeFocus ? Tokens.palette.focus : 'transparent'
        radius: Tokens.layout.radius3XS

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
        anchors.leftMargin: Tokens.layout.pad2XS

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
            buttonText.font.pixelSize: Tokens.layout.fontXS
            buttonText.color: activeFocus ? Tokens.palette.textPrimary : Tokens.palette.textTertiary

            Behavior on buttonText.color { ColorAnim {} }

            onClicked: {
              if (root.selectedModelData === networkColumn.modelData) root.selectedModelData = null;
              else root.selectedModelData = networkColumn.modelData;
            }
          }

          Item {
            Layout.fillWidth: true
            implicitHeight: 1
          }

          StyledIconButton {
            iconSize: Tokens.layout.iconBase
            source: actionsWrapper.netState === QSNetwork.ConnectionState.Connected 
                    || actionsWrapper.netState === QSNetwork.ConnectionState.Disconnecting ? "deny" 
                    : "accept"
            disabled: actionsWrapper.netState === QSNetwork.ConnectionState.Connecting
                      || actionsWrapper.netState === QSNetwork.ConnectionState.Disconnecting

            onClicked: networkColumn.modelData?.connected 
                      ? networkColumn.modelData.disconnect()
                      : actionsWrapper.requestConnection()

            Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
            Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
          }
        }
      }
    }
  }
}