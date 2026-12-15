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
      description = "The Dread-shell launcher";
    };

    greeter = {
      enable = lib.mkEnableOption "the Dread-shell login screen";

      greeterPath = lib.mkOption {
        type = lib.types.str;
        default = "${self}/quickshell/greeter/greeter.qml";
        example = "/home/your_username/dots/quickshell/greeter/greeter.qml";
        description = "The login screen.";
      };

      hyprlandConfig = lib.mkOption {
        type = lib.types.str;
        default = "${self}/hypr/greeter.lua";
        example = "/home/your_username/dots/hypr/greeter.lua";
        description = "The bare Hyprland config used as the login screen background.";
      };

      sessionCommand = lib.mkOption {
        type = lib.types.str;
        default = "Hyprland";
        description = "The command greetd runs once the login screen authenticates you.";
      };

      hyprlandPackage = lib.mkOption {
        type = lib.types.package;
        default = config.programs.hyprland.package;
        defaultText = lib.literalExpression "config.programs.hyprland.package";
        description = "The Hyprland used for the login screen background.";
      };

      package = lib.mkOption {
        type = lib.types.package;
        readOnly = true;
        description = "The login/lock screen launcher (`dread-login`, `dread-login-session`)";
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
        inherit (cfg.greeter) greeterPath hyprlandConfig sessionCommand hyprlandPackage;
      };

      environment.systemPackages = [ cfg.package cfg.greeter.package ];

      # The lock half of the login screen authenticates against this.
      security.pam.services.dread-lock = { };
    }

    (lib.mkIf cfg.greeter.enable {
      services.greetd = {
        enable = true;
        settings.default_session.command =
          lib.getExe' cfg.greeter.package "dread-login-session";
      };

      # Hyprland needs the seat's gpu and input devices as the greeter user.
      users.users.greeter.extraGroups = [ "video" "input" ];
    })
  ]);
}
