import QtQuick
import Quickshell

import qs.services

ItemWrapper {
  id: root
  popout: "audio"

  Image {
    id: icon
    source: Audio.ready && !Audio.muted ? Audio.getAudioIcon(Audio.volume) : Quickshell.iconPath("volume_mute")
    height: 16
    fillMode: Image.PreserveAspectFit
    mipmap: true
  }
}