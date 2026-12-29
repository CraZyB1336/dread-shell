import QtQuick

import qs.config

Text {
  color: Tokens.palette.textPrimary

  font.family: "Satoshi"
  font.pixelSize: Tokens.layout.fontBase
  font.letterSpacing: 1

  renderType: Text.NativeRendering

  Behavior on color { ColorAnim {} }
}