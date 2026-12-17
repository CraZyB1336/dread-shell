import QtQuick

import qs.components.containers


Item {
  id: root

  readonly property ContentContainer container: background

  ContentContainer {
    id: background
    anchors.fill: parent
  }

}