pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

import qs.services
import qs.components

FocusScope {
  id: root

  property string selectedOutput: ""
  property real revealWidth: implicitWidth
  readonly property real columnWidth: 280

  implicitHeight: Audio.outputs.length > 0 ? 300 : connectedColumn.implicitHeight
  implicitWidth: columnWidth

  RowLayout {
    id: container
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    width: root.revealWidth
    spacing: 20

    ColumnLayout {
      Layout.fillHeight: true
      Layout.alignment: Qt.AlignTop
      implicitWidth: root.columnWidth

      spacing: 20

      Column {
        id: connectedColumn
        Layout.preferredWidth: root.columnWidth
        Layout.alignment: Qt.AlignTop

        spacing: 8

        StyledText {
          text: Audio.ready ? "CONNECTED AUDIO OUTPUT" : "NO AUDIO OUTPUT"
          color: '#8e8e8e'
          font.pixelSize: 12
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

        spacing: 8

        StyledText {
          text: "AUDIO OUTPUTS"
          color: '#8e8e8e'
          font.pixelSize: 12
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
      implicitHeight: audioItemRow.implicitHeight + 8 // TODO config token
      Layout.fillWidth: true

      activeFocusOnTab: true

      Keys.onReturnPressed: audioColumn.showActionRequested()
      Keys.onEnterPressed: audioColumn.showActionRequested()
      Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
      Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
      
      Row {
        id: audioItemRow
        spacing: 12

        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 8
        anchors.rightMargin: 8

        Image {
          id: icon
          anchors.verticalCenter: parent.verticalCenter
          source: Audio.getAudioIcon(audioColumn.volume, audioColumn.modelData.audio.muted)
          fillMode: Image.PreserveAspectFit
          height: 16
          smooth: true
          mipmap: true
        }

        StyledText {
          id: audioName
          anchors.verticalCenter: parent.verticalCenter
          text: audioColumn.name
          font.pixelSize: 16
        }
      }

      FocusHoverHandler {
        item: audioItem
      }

      TapHandler {
        onTapped: audioColumn.showActionRequested()
      }

      Rectangle {
        anchors.fill: parent
        color: audioItem.activeFocus ? '#1affffff' : 'transparent'
        radius: 4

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
        anchors.leftMargin: 8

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
            implicitWidth: 40
            implicitHeight: volumeText.implicitHeight

            StyledText {
              id: volumeText
              anchors.right: parent.right
              text: `${(audioColumn.volume * 100).toFixed(0)}%`
              color: '#8e8e8e'
              font.pixelSize: 12
              activeFocusOnTab: false
            }
          }
        }

        RowLayout {
          Layout.fillWidth: true

          StyledButtonAlt {
            text: "PROPERTIES"

            buttonText.font.italic: true
            buttonText.font.pixelSize: 12
            buttonText.color: activeFocus ? "#ffffff" : "#424242"

            Behavior on buttonText.color { ColorAnim {} }
          }

          Item {
            Layout.fillWidth: true
          }

          StyledButton {
            text: audioColumn.modelData.audio.muted ? "Unmute" : "Mute"
            buttonText.font.pixelSize: 12
            onClicked: Audio.toggleMute(audioColumn.modelData)
          }
        }
      }
    }
  }
}