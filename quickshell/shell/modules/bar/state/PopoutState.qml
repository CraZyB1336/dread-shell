import QtQuick

QtObject {
  id: root
  property string currentPopout
  property bool popoutActive

  signal opened()
  signal closed()

  function setPopout(popout: string) {
    if (popoutActive && popout === currentPopout) {
      closePopout();
      return;
    }

    if (popout === "") {
      currentPopout = popout;
      closePopout();
      return;
    }

    currentPopout = popout;
    if (!popoutActive) {
      popoutActive = true;
      opened();
    }
  }

  function closePopout() {
    popoutActive = false;
    closed();
  }
}