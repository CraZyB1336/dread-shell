pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
  id: root

  readonly property PwNode output: Pipewire.defaultAudioSink
  readonly property PwNode input: Pipewire.defaultAudioSource

  readonly property bool ready: output?.ready ?? false
  readonly property real volume: output?.audio?.volume ?? 0
  readonly property bool muted: output?.audio?.muted ?? false

  readonly property real step: 0.01

  readonly property list<PwNode> outputs: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n !== output)
  readonly property list<PwNode> inputs: Pipewire.nodes.values.filter(n => !n.isSink && !n.isStream && n !== input)

  PwObjectTracker {
    objects: root.outputs.concat(root.inputs).concat([root.output, root.input])
  }

  signal changed() // For toast

  function setVolume(node: PwNode, value: real): void {
    if (!node?.ready || !node.audio) return;
    node.audio.muted = false;
    node.audio.volume = Math.max(0, Math.min(1, value));
    if (node === root.output) root.changed();
  }

  function toggleMute(node: PwNode): void {
    if (!node?.ready || !node.audio) return;
    node.audio.muted = !node.audio.muted;
    if (node === root.output) root.changed();
  }

  function increase(): void { root.setVolume(root.output, root.volume + root.step); }
  function decrease(): void { root.setVolume(root.output, root.volume - root.step); }
  function toggleOutputMute(): void { root.toggleMute(root.output); }

  function label(node: PwNode): string {
    if (!node) return "";
    if (!node.isStream) return node.nickname;
    return node.nickname || node.description || node.name;
  }

  function setDefaultOutput(node: PwNode): void { Pipewire.preferredDefaultAudioSink = node; }
  function setDefaultInput(node: PwNode): void { Pipewire.preferredDefaultAudioSource = node; }

  readonly property list<string> audioIcons: [
    Quickshell.iconPath("volume_empty"),
    Quickshell.iconPath("volume_third"),
    Quickshell.iconPath("volume_twothird"),
    Quickshell.iconPath("volume_full")
  ]
  function getAudioIcon(strength: real, muted = false): string {
    if (muted) return Quickshell.iconPath("volume_mute");
    return audioIcons[Math.min(audioIcons.length - 1, Math.floor(Math.max(0, strength) * audioIcons.length))];
  }
}