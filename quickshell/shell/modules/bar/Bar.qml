import QtQuick

import qs.components.containers
import qs.modules.bar.items

Item {
  id: root

  readonly property ContentContainer container: background

  ContentContainer {
    id: background
    anchors.fill: parent

    Workspaces {
      anchors.verticalCenter: parent.verticalCenter
    }
  }
}