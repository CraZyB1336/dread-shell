import QtQuick

import qs.components
import qs.components.containers

ContentContainer {
  id: root

  implicitHeight: text.implicitHeight + paddingX * 2
  implicitWidth: text.implicitWidth + paddingY * 2

  border.width: 1
  border.color: "#424242"

  StyledText {
    id: text
    text: "BABABABB"
  }
}