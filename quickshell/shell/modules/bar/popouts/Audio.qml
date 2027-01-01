pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

import qs.services
import qs.components
import qs.config

FocusScope {
  id: root

  property string selectedOutput: ""
  property real revealWidth: implicitWidth

  implicitHeight: Audio.outputs.length > 0 ? Tokens.layout.audioNetColumnWidth : connectedColumn.implicitHeight
  implicitWidth: Tokens.layout.audioNetColumnWidth

  RowLayout {
    id: container
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    width: root.revealWidth
    spacing: Tokens.layout.spacingLG

    ColumnLayout {
      Layout.fillHeight: true
      Layout.alignment: Qt.AlignTop
      implicitWidth: Tokens.layout.audioNetColumnWidth

      spacing: Tokens.layout.spacingLG

      Column {
        id: connectedColumn
        Layout.preferredWidth: Tokens.layout.audioNetColumnWidth
        Layout.alignment: Qt.AlignTop

        spacing: Tokens.layout.spacing2XS

        StyledText {
          text: Audio.ready ? "CONNECTED AUDIO OUTPUT" : "NO AUDIO OUTPUT"
          color: Tokens.palette.textSecondary
          font.pixelSize: Tokens.layout.fontXS
          activeFocusOnTab: false
        }

        AudioItem {
          modelData: Audio.output
          width: connectedColumn.width
          visible: Audio.ready
          showActions: root.selectedOutput === `${name}-connected`
          onShowActionRequested: {
            const key = `${name}-connected`;
            if (root.selectedOutput === key) root.selectedOutput = "";
            else root.selectedOutput = key;
          }
        }
      }

      ColumnLayout {
        visible: Audio.outputs.length > 0
        Layout.fillWidth: true
        Layout.fillHeight: true

        spacing: Tokens.layout.spacing2XS

        StyledText {
          text: "AUDIO OUTPUTS"
          color: Tokens.palette.textSecondary
          font.pixelSize: Tokens.layout.fontXS
          activeFocusOnTab: false
        }

        StyledFlickable {
          id: flickable

          Layout.fillHeight: true
          Layout.fillWidth: true

          showScrollBar: contentHeight > height
          contentHeight: audiosColumn.implicitHeight
          implicitHeight: contentHeight

          activeFocusOnTab: false

          ColumnLayout {
            id: audiosColumn
            width: flickable.width

            Repeater {
              model: ScriptModel {
                values: [...Audio.outputs]
              }

              delegate: AudioItem {
                required property int index

                showActions: root.selectedOutput === `${name}-${index}`

                Layout.fillWidth: true

                itemRow.onActiveFocusChanged: if (itemRow.activeFocus) flickable.ensureVisible(itemRow)
                onHeightChanged: if (itemRow.activeFocus) flickable.ensureVisible(this)
                onShowActionRequested: {
                  const key = `${name}-${index}`;
                  if (root.selectedOutput === key) root.selectedOutput = "";
                  else root.selectedOutput = key;
                }
              }
            }
          }
        }
      }
    }
  }

  component AudioItem: ColumnLayout {
    id: audioColumn

    required property var modelData
    property real volume: modelData?.audio?.volume ?? 0.0
    property string name: Audio.label(modelData) ?? "Unknown"
    property bool showActions
    readonly property Item itemRow: audioItem

    signal showActionRequested()

    Item {
      id: audioItem
      implicitHeight: audioItemRow.implicitHeight + Tokens.layout.pad2XS
      Layout.fillWidth: true

      activeFocusOnTab: true

      Keys.onReturnPressed: audioColumn.showActionRequested()
      Keys.onEnterPressed: audioColumn.showActionRequested()
      Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
      Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
      
      Row {
        id: audioItemRow
        spacing: Tokens.layout.spacingXS

        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Tokens.layout.pad2XS
        anchors.rightMargin: Tokens.layout.pad2XS

        StyledIcon {
          id: icon
          anchors.verticalCenter: parent.verticalCenter
          source: Audio.getAudioIcon(audioColumn.volume, audioColumn.modelData.audio.muted)
          size: Tokens.layout.spacingBase
          heightBased: true
        }

        StyledText {
          id: audioName
          anchors.verticalCenter: parent.verticalCenter
          text: audioColumn.name
          font.pixelSize: Tokens.layout.fontBase
        }
      }

      HoverHandler {
        id: hover
      }

      TapHandler {
        onTapped: audioColumn.showActionRequested()
      }

      Rectangle {
        anchors.fill: parent
        color: hover.hovered ? Tokens.palette.hover : audioItem.activeFocus ? Tokens.palette.focus : 'transparent'
        radius: Tokens.layout.radius3XS

        Behavior on color { ColorAnim {} }
      }
    }

    Item {
      id: actionsWrapper
      Layout.fillWidth: true
      implicitHeight: audioColumn.showActions ? actions.implicitHeight : 0
      visible: implicitHeight > 0
      clip: true

      activeFocusOnTab: false

      Behavior on implicitHeight { Anim {} }

      ColumnLayout {
        id: actions
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: Tokens.layout.pad2XS

        RowLayout {
          Layout.fillWidth: true
          spacing: 0

          StyledSlider {
            Layout.fillWidth: true
            from: 0
            to: 1
            value: audioColumn.volume
            stepSize: bigStep ? 0.1 : 0.01
            property bool bigStep: false

            Keys.onPressed: (event) => {
              if (event.key === Qt.Key_Shift) bigStep = true;
              else bigStep = false;
            }

            Keys.onReleased: (event) => {
              if (event.key === Qt.Key_Shift) bigStep = false;
            }

            onMoved: Audio.setVolume(audioColumn.modelData, value)
          }

          Item {
            implicitWidth: Tokens.layout.fontBase * 2.5
            implicitHeight: volumeText.implicitHeight

            StyledText {
              id: volumeText
              anchors.right: parent.right
              text: `${(audioColumn.volume * 100).toFixed(0)}%`
              color: Tokens.palette.textSecondary
              font.pixelSize: Tokens.layout.fontXS
              activeFocusOnTab: false
            }
          }
        }

        RowLayout {
          Layout.fillWidth: true

          StyledButtonAlt {
            text: "PROPERTIES"

            buttonText.font.italic: true
            buttonText.font.pixelSize: Tokens.layout.fontBase
            buttonText.color: activeFocus ? Tokens.palette.textPrimary : Tokens.palette.textTertiary

            Behavior on buttonText.color { ColorAnim {} }
          }

          Item {
            Layout.fillWidth: true
          }

          StyledIconButton {
            iconSize: Tokens.layout.iconBase
            source: audioColumn.modelData.audio.muted ? "volume_third" : "volume_mute"
            onClicked: Audio.toggleMute(audioColumn.modelData)
          }

          StyledIconButton {
            iconSize: Tokens.layout.iconBase
            disabled: audioColumn.modelData === Audio.output
            source: "accept"
            onClicked: Audio.setDefaultOutput(audioColumn.modelData)
          }
        }
      }
    }
  }
}