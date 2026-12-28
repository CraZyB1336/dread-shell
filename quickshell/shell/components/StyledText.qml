import QtQuick

import qs.config

Text {
  color: Tokens.palette.textPrimary

  font.family: "Satoshi"
  font.pixelSize: 16
  font.letterSpacing: 1

  renderType: Text.NativeRendering

  Behavior on color { ColorAnim {} }
}