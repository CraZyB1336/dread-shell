pragma Singleton

import QtQuick
import Quickshell

import qs.modules.modal

Singleton {
  id: root

  property DialogEntry current: null
  property var queue: []

  function confirm(options) {
    queue.push(options);
    next();
  }

  function next() {
    if (current !== null || queue.length === 0) return;
    current = queue.shift();
  }

  function accept() {
    const c = current;
    current = null;
    c?.accepted();
    next();
  }

  function reject() {
    const c = current;
    current = null;
    c?.rejected();
    next();
  }

  onCurrentChanged: if (current === null) Qt.callLater(next)
}