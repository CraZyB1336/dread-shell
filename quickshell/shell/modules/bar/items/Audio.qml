import QtQuick
import Quickshell

import qs.components
import qs.services

ItemWrapper {
  id: root
  popout: "audio"

  StyledIcon {
    id: icon
    source: Audio.ready ? Audio.getAudioIcon(Audio.volume, Audio.muted) : Quickshell.iconPath("volume_mute")
    size: 16
    heightBased: true
  }
}