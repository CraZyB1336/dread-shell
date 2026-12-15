{
  description = "Dread-shell: a Quickshell desktop shell";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        plugin = pkgs.callPackage ./nix/plugin.nix { };
        shell = pkgs.callPackage ./nix/shell.nix {
          dread-plugin = plugin;
          shellPath = "${self}/quickshell/shell";
        };
        greeter = pkgs.callPackage ./nix/greeter.nix {
          hyprlandPackage = pkgs.hyprland;
          greeterPath = "${self}/quickshell/greeter/greeter.qml";
          hyprlandConfig = "${self}/hypr/greeter.lua";
          sessionCommand = "Hyprland";
        };
        default = shell;
      });

      nixosModules.default = import ./nix self;

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          inputsFrom = [ self.packages.${pkgs.stdenv.hostPlatform.system}.plugin ];
          packages = [ pkgs.quickshell pkgs.clang-tools ];
        };
      });
    };
}