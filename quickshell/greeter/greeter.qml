// The Dread login screen.
//
// One file, two modes, selected with DREAD_LOGIN_MODE:
//
//   login (default)  Runs as the `greeter` user under greetd, on top of a bare
//                    Hyprland session (hypr/greeter.lua) which provides the
//                    background. Authenticates through the greetd protocol and
//                    hands the session over once greetd is happy.
//   lock             Runs inside the live session as an ext-session-lock
//                    surface and authenticates through PAM (/etc/pam.d/dread-lock).
//
// Everything below is shared between the two; only the window type and the
// authentication backend differ.

pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.Greetd
import Quickshell.Services.Pam

ShellRoot {
  id: root

  readonly property bool lockMode: Quickshell.env("DREAD_LOGIN_MODE") === "lock"

  // What greetd should start once we are authenticated.
  readonly property string sessionCommand: Quickshell.env("DREAD_LOGIN_SESSION") || "Hyprland"

  // Who we log in / unlock as. In lock mode this is always the session owner.
  property string username: Quickshell.env("DREAD_LOGIN_USER")
    || Quickshell.env("USER")
    || Quickshell.env("LOGNAME")
    || ""

  property string message: ""
  property bool error: false
  property bool busy: false

  // Held between submitting the form and the backend asking for it.
  property string pendingResponse: ""

  // Emitted on a failed attempt so every surface can clear its password field.
  signal rejected()

  function authenticate(password: string) {
    if (root.busy || password.length === 0)
      return;

    root.pendingResponse = password;
    root.busy = true;
    root.error = false;
    root.message = "Authenticating…";

    if (root.lockMode) {
      pam.start();
    } else if (!Greetd.available) {
      root.fail("greetd is not available");
    } else {
      Greetd.createSession(root.username);
    }
  }

  function fail(reason: string) {
    root.pendingResponse = "";
    root.busy = false;
    root.error = true;
    root.message = reason || "Authentication failed";

    if (!root.lockMode && Greetd.state !== GreetdState.Inactive)
      Greetd.cancelSession();

    root.rejected();
  }

  // ---------------------------------------------------------------- backends

  Connections {
    target: Greetd
    enabled: !root.lockMode

    function onAuthMessage(message: string, error: bool, responseRequired: bool, echoResponse: bool) {
      if (responseRequired) {
        Greetd.respond(root.pendingResponse);
      } else {
        root.message = message;
        root.error = error;
      }
    }

    function onAuthFailure(message: string) {
      root.fail(message);
    }

    function onReadyToLaunch() {
      root.message = "Starting session…";
      Greetd.launch([root.sessionCommand], [], false);
    }

    // greetd only starts the session once the greeter is gone, so tear down the
    // bare Hyprland we are sitting on.
    function onLaunched() {
      Hyprland.dispatch("exit");
    }

    function onError(error: string) {
      root.fail(error);
    }
  }

  PamContext {
    id: pam

    config: "dread-lock"
    user: root.username

    onPamMessage: {
      if (pam.responseRequired) {
        pam.respond(root.pendingResponse);
      } else if (pam.message !== "") {
        root.message = pam.message;
        root.error = pam.messageIsError;
      }
    }

    onCompleted: result => {
      if (result === PamResult.Success) {
        root.pendingResponse = "";
        // Unlock first and quit from onLastWindowClosed below; exiting before
        // the compositor has processed the unlock leaves the session locked.
        lock.locked = false;
      } else if (result === PamResult.MaxTries) {
        root.fail("Too many attempts");
      } else {
        root.fail("Incorrect password");
      }
    }

    onError: error => root.fail(PamError.toString(error))
  }

  // Unlocking destroys the lock surfaces; that is our cue to go away.
  Connections {
    target: Quickshell

    function onLastWindowClosed() {
      Qt.quit();
    }
  }

  // ---------------------------------------------------------------- windows

  // Login: a fullscreen overlay layer over the bare Hyprland background.
  Variants {
    model: root.lockMode ? [] : Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
    // qmllint enable uncreatable-type
      required property var modelData

      screen: modelData
      color: "transparent"
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "dread:login"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }

      LoginPanel {
        anchors.fill: parent
      }
    }
  }

  // Lock: the same panel, on a session lock surface per screen.
  WlSessionLock {
    id: lock

    locked: root.lockMode

    WlSessionLockSurface {
      color: "transparent"

      LoginPanel {
        anchors.fill: parent
      }
    }
  }

  // ------------------------------------------------------------------- views

  SystemClock {
    id: clock

    precision: SystemClock.Minutes
  }

  component Field: Rectangle {
    id: field

    property alias text: input.text
    property bool password: false
    property string placeholder: ""

    signal submitted(string text)

    function grabFocus() {
      input.forceActiveFocus();
    }

    implicitWidth: 280
    implicitHeight: 40
    radius: 8
    color: "#1a1a1a"
    border.width: 1
    border.color: input.activeFocus ? "#351010" : "#2a2a2a"

    TextInput {
      id: input

      anchors.fill: parent
      anchors.leftMargin: 12
      anchors.rightMargin: 12

      verticalAlignment: TextInput.AlignVCenter
      color: "#f0f0f0"
      selectionColor: "#351010"
      selectedTextColor: "#ffffff"
      font.pixelSize: 15
      clip: true
      enabled: !root.busy
      echoMode: field.password ? TextInput.Password : TextInput.Normal
      passwordCharacter: "•"

      onAccepted: field.submitted(input.text)

      Text {
        anchors.verticalCenter: parent.verticalCenter
        visible: input.text.length === 0
        text: field.placeholder
        color: "#6a6a6a"
        font: input.font
      }
    }
  }

  component LoginPanel: Item {
    Rectangle {
      anchors.fill: parent
      // Lock mode has to hide the desktop; login mode lets the bare Hyprland
      // background show through.
      color: root.lockMode ? "#f2000000" : "#80000000"
    }

    Column {
      anchors.centerIn: parent
      spacing: 6

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(clock.date, "HH:mm")
        color: "#f0f0f0"
        font.pixelSize: 72
        font.weight: Font.Light
      }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        bottomPadding: 24
        text: Qt.formatDateTime(clock.date, "dddd d MMMM")
        color: "#9a9a9a"
        font.pixelSize: 16
      }

      Field {
        id: userField

        anchors.horizontalCenter: parent.horizontalCenter
        visible: !root.lockMode
        placeholder: "Username"
        text: root.username

        onSubmitted: text => {
          root.username = text;
          passwordField.grabFocus();
        }
      }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.lockMode
        bottomPadding: 6
        text: root.username
        color: "#f0f0f0"
        font.pixelSize: 18
      }

      Field {
        id: passwordField

        anchors.horizontalCenter: parent.horizontalCenter
        password: true
        placeholder: "Password"

        onSubmitted: text => {
          if (!root.lockMode)
            root.username = userField.text;
          root.authenticate(text);
        }
      }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        topPadding: 6
        width: passwordField.width
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.message
        color: root.error ? "#e06060" : "#9a9a9a"
        font.pixelSize: 13
      }
    }

    Connections {
      target: root

      function onRejected() {
        passwordField.text = "";
        passwordField.grabFocus();
      }
    }

    Component.onCompleted: passwordField.grabFocus()
  }
}
