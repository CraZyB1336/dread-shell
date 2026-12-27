pragma Singleton

import QtQuick
import Quickshell

Singleton {
  id: root

  property string globalPath: "~"

  function formatSize(size: int): string {
    if (!(size > 0)) return "0B";

    const units = ["B", "KB", "MB", "GB", "TB", "PB"];

    let unit = 0;
    let value = size;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }

    const text = unit === 0 ? String(value) : value.toFixed(value < 10 ? 1 : 0);
    if (text === "1024" && unit < units.length - 1) return `1.0 ${units[unit + 1]}`;

    return `${text} ${units[unit]}`;
  }
}