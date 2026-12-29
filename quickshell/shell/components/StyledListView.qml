import QtQuick
import QtQuick.Controls

import qs.components
import qs.config

ListView {
  id: root

  property bool showScrollBar: contentHeight > height

  boundsBehavior: Flickable.StopAtBounds
  clip: true

  function ensureIndexVisible(index: int) {
    if (index < 0 || index >= count) return;
    scrollAnim.stop();

    const from = contentY;
    positionViewAtIndex(index, ListView.Contain);
    const to = contentY;
    if (to === from) return;

    contentY = from;
    scrollAnim.to = to;
    scrollAnim.start();
  }

  Anim {
    id: scrollAnim
    duration: Tokens.animation.faster
    target: root
    property: "contentY"
  }

  ScrollBar.vertical: ScrollBar {
    policy: root.showScrollBar ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
    opacity: hovered || hover.hovered ? 1.0 : 0.0

    Behavior on opacity { Anim {} }
  }

  HoverHandler {
    id: hover
    cursorShape: Qt.PointingHandCursor
  }
}