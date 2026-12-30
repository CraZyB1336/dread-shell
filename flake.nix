{
  description = "Dread-shell: a Quickshell desktop shell";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];

      # Nix function to create attributes for all entries in systems. 
      # { x86_64-linux: ...; aarch64-linux: ...; }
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
        };
        fonts = pkgs.callPackage ./nix/fonts.nix { };
        files = pkgs.callPackage ./nix/files.nix { };
        default = shell;
      });

      nixosModules.default = import ./nix self; # imports default.nix.

      # nix develop c++ and quickshell environment
      devShells = forAllSystems (pkgs:
        let
          plugin = self.packages.${pkgs.stdenv.hostPlatform.system}.plugin;
        in
        {
          default = pkgs.mkShell {
            # Takes the self.packages.(x86 or aarch64).plugin attribute and takes its build dependency outputs.
            inputsFrom = [ plugin ];
            packages = [ pkgs.quickshell pkgs.clang-tools pkgs.qt6.qtdeclarative ];
            shellHook = ''
              export QML_IMPORT_PATH="${plugin}/${pkgs.qt6.qtbase.qtQmlPrefix}''${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
            '';
          };
        });
    };
}