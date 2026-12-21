import QtQuick

QtObject {
  id: root
  property string currentPopout
  property bool popoutActive

  function setPopout(popout: string) {
    if (popout === currentPopout) {
      currentPopout = "";
      popoutActive = false;
      return;
    }

    if (popout === "") root.popoutActive = false;
    else root.popoutActive = true;
    root.currentPopout = popout;
  }
}