import QtQuick

HoverHandler {
  id: root

  required property Item item

  onHoveredChanged: {
    if (hovered) item.forceActiveFocus(true);
  }
  cursorShape: Qt.PointingHandCursor
}