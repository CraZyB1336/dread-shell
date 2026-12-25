import QtQuick

HoverHandler {
  id: root

  required property Item item

  onHoveredChanged: {
    if (hovered) item.forceActiveFocus(true);
    else item.focus = false;
  }
  cursorShape: Qt.PointingHandCursor
}