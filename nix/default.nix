self:
{ config, lib, pkgs, ... }:
let
  cfg = config.programs.dread;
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
