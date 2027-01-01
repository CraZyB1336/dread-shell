import QtQuick

QtObject {
  property string title
  property string text
  property string acceptLabel: "OK"
  property string rejectLabel: "Cancel"
  property bool destructive: false

  signal accepted()
  signal rejected()
}