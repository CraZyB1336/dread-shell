import QtQuick
import Quickshell

import qs.services

ItemWrapper {
  id: root
  popout: "audio"

  Image {
    id: icon
    source: Audio.ready ? Audio.getAudioIcon(Audio.volume, Audio.muted) : Quickshell.iconPath("volume_mute")
    height: 16
    fillMode: Image.PreserveAspectFit
    smooth: true
    mipmap: true
  }
}