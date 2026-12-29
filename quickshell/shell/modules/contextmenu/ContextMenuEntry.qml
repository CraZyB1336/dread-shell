import QtQuick
import Quickshell

QtObject {
  property string text
  property string icon
  property bool iconHeightBased: false
  property bool iconWidthBased: false
  property bool enabled: true
  property bool isSeparator: false
  property int buttonType: QsMenuButtonType.None
  property int checkState: Qt.Unchecked

  default property list<ContextMenuEntry> entries
  readonly property bool hasChildren: entries.length > 0

  signal triggered()
}