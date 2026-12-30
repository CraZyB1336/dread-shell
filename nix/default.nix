self:
{ config, lib, pkgs, ... }:
let
  cfg = config.programs.dread;
  shellUnit = "dread-shell";
in
{
  options.programs.dread = {
    enable = lib.mkEnableOption "Dread-shell";

    shellPath = lib.mkOption {
      type = lib.types.str;
      default = "${self}/quickshell/shell";
      example = "/home/your_username/dots/quickshell/shell";
      description = "The Dread-shell path.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      description = "Dread-shell launcher";
    };

    greeter = {
      enable = lib.mkEnableOption "Dread-shell login";

      greeterPath = lib.mkOption {
        type = lib.types.str;
        default = "${self}/quickshell/greeter/greeter.qml";
        example = "/home/your_username/dots/quickshell/greeter/greeter.qml";
        description = "Dread-shell login screen.";
      };

      hyprlandConfig = lib.mkOption {
        type = lib.types.str;
        default = "${self}/hypr/greeter.lua";
        example = "/home/your_username/dots/hypr/greeter.lua";
        description = "A bare Hyprland config for the login screen.";
      };

      hyprlandPackage = lib.mkOption {
        type = lib.types.package;
        default = config.programs.hyprland.package;
        defaultText = lib.literalExpression "config.programs.hyprland.package";
        description = "The Hyprland package for the login screen.";
      };

      package = lib.mkOption {
        type = lib.types.package;
        readOnly = true;
        description = "Dread-shell login/lock screen launcher.";
      };
    };

    files = {
      enable = lib.mkEnableOption "Use Dread-shell's File Manager and File Picker";

      systemd.enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Runs the file manager and file picker as a systemd service. Should only be used if the shell is not active";
      };

      portalDesktops = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "common" ];
        example = [ "common" "hyprland" ];
        description = "Decides which portal.conf the file picker gets";
      };

      gtkUsePortal = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Make GTK apps use the portal file picker instead of built in ones";
      };

      package = lib.mkOption {
        type = lib.types.package;
        readOnly = true;
        description = "Dread-shell file manager and file picker";
      };
    };

    hypr = {
      symlinkConfig = lib.mkEnableOption "Symlink Dread's Hyprland config";

      user = lib.mkOption {
        type = lib.types.str;
        example = "your_username";
        description = "Must define a user for who to link the hyprland config with.";
      };

      configDir = lib.mkOption {
        type = lib.types.str;
        default = "${self}/hypr";
        example = "/home/your_username/dots/hypr";
        description = "Folder where ~/.config/hypr points to.";
      };
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      programs.dread.package = pkgs.callPackage ./shell.nix {
        dread-plugin = pkgs.callPackage ./plugin.nix { };
        inherit (cfg) shellPath;
      };

      programs.dread.greeter.package = pkgs.callPackage ./greeter.nix {
        inherit (cfg.greeter) greeterPath hyprlandConfig hyprlandPackage;
      };

      programs.dread.files.package = pkgs.callPackage ./files.nix {
        dbusActivation = cfg.files.systemd.enable;
      };

      environment.systemPackages = [ 
        cfg.package
        cfg.greeter.package
        (pkgs.callPackage ./icons.nix { })
      ];
      
      security.pam.services.dread-lock = { };

      fonts.packages = [ (pkgs.callPackage ./fonts.nix { }) ];
    }

    (lib.mkIf cfg.greeter.enable {
      services.greetd = {
        enable = true;
        settings.default_session.command =
          lib.getExe' cfg.greeter.package "dread-login-session";
      };
      users.users.greeter.extraGroups = [ "video" "input" ];
    })

    (lib.mkIf cfg.files.enable {
      environment.systemPackages = [ cfg.files.package ];
      services.dbus.packages = [ cfg.files.package ];

      xdg.portal = {
        enable = true;
        extraPortals = [ cfg.files.package ];
        config = lib.genAttrs cfg.files.portalDesktops (_: {
          "org.freedesktop.impl.portal.FileChooser" = [ "dread" ];
        });
      };

      xdg.mime.defaultApplications."inode/directory" = "dread-files.desktop";

      environment.sessionVariables = lib.mkIf cfg.files.gtkUsePortal {
        GTK_USE_PORTAL = "1";
        GDK_DEBUG = "portals";
      };

      systemd.user.services.dread-shell = lib.mkIf cfg.files.systemd.enable {
        description = "Dread-shell";
        partOf = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        wantedBy = [ "graphical-session.target" ];
        serviceConfig = {
          ExecStart = lib.getExe cfg.package;
          Restart = "on-failure";
        };
      };
    })

    (lib.mkIf cfg.hypr.symlinkConfig (
      let
        user = cfg.hypr.user;
        home = config.users.users.${user}.home;
        runuser = "${pkgs.util-linux}/bin/runuser -u ${lib.escapeShellArg user} --";
      in
      {
        system.activationScripts.dread-hypr-config = {
          deps = [ "users" ];
          text = ''
            link=${lib.escapeShellArg "${home}/.config/hypr"}
            target=${lib.escapeShellArg cfg.hypr.configDir}

            if [ -e "$link" ] && [ ! -L "$link" ]; then
              echo "dread: $link exists and is not a symlink, leaving it alone" >&2
            else
              ${runuser} ${pkgs.coreutils}/bin/mkdir -p ${lib.escapeShellArg "${home}/.config"}
              ${runuser} ${pkgs.coreutils}/bin/ln -sfn "$target" "$link"
            fi
          '';
        };
      }
    ))
  ]);
}
