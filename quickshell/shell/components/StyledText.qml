import QtQuick

Text {
  color: "#ffffff" // TODO change to config

  font.family: "Satoshi"
  font.pixelSize: 16
  font.letterSpacing: 1

  renderType: Text.NativeRendering

  Behavior on color { ColorAnim {} }
}