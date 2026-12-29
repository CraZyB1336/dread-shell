import QtQuick

import qs.components
import qs.components.containers
import qs.config

ContentContainer {
  id: root

  implicitHeight: text.implicitHeight + paddingX * 2
  implicitWidth: text.implicitWidth + paddingY * 2

  border.width: Tokens.layout.borderWidth
  border.color: Tokens.palette.border

  StyledText {
    id: text
    text: "BABABABB"
  }
}