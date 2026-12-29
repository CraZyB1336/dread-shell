import QtQuick
import QtQuick.Controls

import qs.components
import qs.config

Flickable {
  id: root

  property bool showScrollBar: true

  boundsBehavior: Flickable.StopAtBounds
  clip: true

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
  }
}