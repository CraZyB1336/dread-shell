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
  };

  config = lib.mkIf cfg.enable {
    programs.dread.package = pkgs.callPackage ./shell.nix {
      dread-plugin = pkgs.callPackage ./plugin.nix { };
      inherit (cfg) shellPath;
    };

    environment.systemPackages = [ cfg.package ];
  };
}

