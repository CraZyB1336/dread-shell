import QtQuick
import QtQuick.Controls

import qs.components

Flickable {
  id: root

  property bool showScrollBar: true

  boundsBehavior: Flickable.StopAtBounds
  clip: true

  ScrollBar.vertical: ScrollBar {
    policy: root.showScrollBar ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
    opacity: hover.hovered ? 1.0 : 0.0

    Behavior on opacity { Anim {} }
  }


  HoverHandler {
    id: hover
  }
}