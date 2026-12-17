pragma Singleton

import QtQuick
import Quickshell

Singleton {
  readonly property date date: clock.date
  readonly property int hours: clock.hours
  readonly property int minutes: clock.minutes
  readonly property int seconds: clock.seconds

  readonly property list<string> formattedTimeComponents: Qt.formatDateTime(clock.date, "hh:mm:ss").split(":")
  readonly property string hourStr: formattedTimeComponents[0] ?? ""
  readonly property string minuteStr: formattedTimeComponents[1] ?? ""
  readonly property string secondStr: formattedTimeComponents[2] ?? ""

  SystemClock {
    id: clock
    precision: SystemClock.Seconds
  }
}