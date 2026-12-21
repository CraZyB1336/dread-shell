import QtQuick

import qs.components.containers

Item {
  id: root

  readonly property ContentContainer container: background

  implicitHeight: background.implicitHeight
  implicitWidth: background.implicitWidth

  ContentContainer {
    id: background

    implicitHeight: 120
    implicitWidth: 300
    border.width: 0
  }
}