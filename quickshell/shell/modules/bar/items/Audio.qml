import QtQuick
import Quickshell

import qs.components
import qs.services
import qs.config

ItemWrapper {
  id: root
  popout: "audio"

  StyledIcon {
    id: icon
    source: Audio.ready ? Audio.getAudioIcon(Audio.volume, Audio.muted) : Quickshell.iconPath("volume_mute")
    size: Tokens.layout.iconBase
    heightBased: true
  }
}