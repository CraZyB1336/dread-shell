import QtQuick

Image {
  property int size: 16
  property bool heightBased: false
  property bool widthBased: false

  asynchronous: true
  width: if (!heightBased) size
  height: if (!widthBased) size
  fillMode: Image.PreserveAspectFit
  smooth: true
  mipmap: true
  activeFocusOnTab: false
}