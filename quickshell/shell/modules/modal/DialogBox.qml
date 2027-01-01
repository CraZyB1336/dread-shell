import QtQuick
import QtQuick.Layouts

import qs.components.containers
import qs.components
import qs.services
import qs.config

ContentContainer {
  id: root

  implicitHeight: container.implicitHeight + paddingY * 2
  implicitWidth: container.implicitWidth + paddingX * 2

  radius: Tokens.layout.radius2XS

  ColumnLayout {
    id: container

    StyledText {
      text: Dialog.current?.title ?? "Title"
    }

    StyledText {
      text: Dialog.current?.text ?? ""
    }

    StyledButtonAlt {
      text: Dialog.current?.rejectLabel 
      buttonText.font.italic: true
    }

    StyledButtonAlt {
      text: Dialog.current?.acceptLabel
      buttonText.font.italic: true
    }
  }
}