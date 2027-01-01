pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell

import qs.components
import qs.components.containers
import qs.config
import qs.services

ContentContainer {
  id: root

  property bool showContextMenu: false
  property bool trueClose: true
  property real maxWidth: 100
  property real revealHeight: 0.0

  visible: !trueClose
  focus: showContextMenu
  
  implicitWidth: maxWidth + paddingX * 2 + Tokens.layout.pad3XS * 2
  implicitHeight: (container.implicitHeight + paddingY * 2) * revealHeight

  border.width: Tokens.layout.borderWidth
  border.color: Tokens.palette.border
  radius: Tokens.layout.radius2XS
  clip: true

  onShowContextMenuChanged: {
    if (root.showContextMenu) {
      root.trueClose = false;
      openAnim.restart();
    } else {
      closeAnim.restart();
      root.trueClose = false;
    }
  }

  SequentialAnimation {
    id: openAnim

    Anim {
      target: root
      property: "revealHeight"
      from: 0
      to: 1
    }
  }

  SequentialAnimation {
    id: closeAnim

    Anim {
      target: root
      property: "revealHeight"
      from: 1
      to: 0
    }
  }

  ColumnLayout {
    id: container

    spacing: Tokens.layout.spacing4XS

    Repeater {
      model: ContextMenu.content?.entries ?? null

      delegate: Item {
        id: rowItem
        required property ContextMenuEntry modelData
        readonly property bool isItem: !modelData.isSeparator

        visible: modelData.enabled

        implicitHeight: isItem ? rowLayout.height + Tokens.layout.pad3XS * 2 : Tokens.layout.borderWidth * 3
        implicitWidth: root.maxWidth + Tokens.layout.pad3XS * 2

        opacity: modelData.enabled ? 1.0 : 0.5

        RowLayout {
          id: rowLayout
          visible: rowItem.isItem
          anchors.verticalCenter: parent.verticalCenter
          anchors.left: parent.left
          anchors.leftMargin: Tokens.layout.pad3XS

          spacing: Tokens.layout.spacing2XS

          Component.onCompleted: {
            root.maxWidth = Math.max(width, root.maxWidth);
          }

          Item {
            implicitWidth: Tokens.layout.iconBase
            implicitHeight: Tokens.layout.iconBase

            StyledIcon {
              size: Tokens.layout.iconBase
              source: Quickshell.iconPath(rowItem.modelData.icon)
              heightBased: rowItem.modelData.iconHeightBased
              widthBased: rowItem.modelData.iconWidthBased
            }
          }

          StyledText {
            Layout.alignment: Qt.AlignVCenter
            text: rowItem.modelData.text
            Layout.fillWidth: true
            font.pixelSize: Tokens.layout.fontSM
          }
        }

        Rectangle {
          visible: !rowItem.isItem
          anchors.centerIn: parent
          implicitWidth: parent.implicitWidth
          implicitHeight: Tokens.layout.borderWidth
          color: Tokens.palette.border
        }

        Rectangle {
          anchors.fill: parent
          radius: Tokens.layout.radius3XS
          color: hover.hovered ? Tokens.palette.hover : "transparent"

          Behavior on color { ColorAnim {} }
        }

        HoverHandler {
          id: hover
          enabled: rowItem.isItem && rowItem.modelData.enabled
          cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
          enabled: rowItem.isItem && rowItem.modelData.enabled
          onTapped: rowItem.modelData.triggered()
        }
      }
    }
  }
}