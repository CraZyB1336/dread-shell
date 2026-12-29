import QtQuick
import Quickshell.Io

JsonObject {
  property real fastest: 100
  property real faster: 200
  property real fast: 300
  property real slow: 600
  property real slower: 900
  property real slowest: 1200

  readonly property real debounce: 150

  property int easingType: Easing.OutCubic
}