pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Greetd
import Quickshell.Services.Pam

Singleton {
  id: root
  readonly property bool loginMode: Greetd.available
  property string username: Quickshell.env("USER") || Quickshell.env("LOGNAME") || ""

  property string passwordRespond: ""
  property string message: ""
  property bool error: false
  property bool busy: false
  property bool lock: true
  property bool hiddenPassword: true

  signal rejected()

  function fail(message: string) {
    root.passwordRespond = "";
    root.error = true;
    root.busy = false;
    root.message = message || "Failed to authenticate";

    if (loginMode) Greetd.cancelSession();
    root.rejected();
  }

  function authenticate(password: string) {
    if (root.busy || password === "") return;
    root.passwordRespond = password;
    root.busy = true;
    root.error = false;
    root.message = "Authenticating...";

    if (loginMode) Greetd.createSession(username);
    else if (!pam.start()) root.message = "Failed to start PAM";
  }

  // Greetd
  readonly property list<string> command: ["start-hyprland"]
  Connections {
    target: Greetd
    enabled: root.loginMode

    function onAuthMessage(message: string, error: bool, responseRequired: bool, echoResponse: bool): void {
      if (responseRequired) {
        Greetd.respond(root.passwordRespond);        
      } else {
        root.message = message;
        root.error = error;
      }
    }

    function onAuthFailure(message: string) {
      root.fail(message);
    }

    function onError(error: string) {
      root.fail(error);
    }

    function onReadyToLaunch() {
      root.message = "Welcome back";
      Greetd.launch(root.command, [], false);
    }

    function onLaunched() {
      Hyprland.dispatch("exit");
    }
  }

  // Pam context
  PamContext {
    id: pam
    config: "dread-lock"
    user: root.username

    onPamMessage: {
      if (pam.responseRequired) {
        pam.respond(root.passwordRespond);
      } else {
        root.message = pam.message;
        root.error = pam.messageIsError;
      }
    }

    onCompleted: (result) => {
      switch (result) {
        case PamResult.MaxTries:
          root.fail("Maximum attempts reached");
          break;
        case PamResult.Failed:
          root.fail("Incorrect password");
          break;
        case PamResult.Error: // This also handles the onError
          root.fail(pam.message);
          break;
        case PamResult.Success:
          root.passwordRespond = "";
          root.lock = false;
          Qt.quit();
          break;
        default: break;
      };
    }
  } 
}