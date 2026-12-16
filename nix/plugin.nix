{ lib, stdenv, cmake, ninja, qt6 }:
stdenv.mkDerivation { # nixpkgs standard package builder
  pname = "dread-plugin";
  version = "0.1.0";

  # Cleans the source with a custom filter.
  src = lib.cleanSourceWith {
    name = "dread-plugin-source";
    src = lib.cleanSource ../plugins; # finds the plugins folder. Removes .git, backups, and swap files and prob more idk.

    # Two parameter function. BasenameOf takes the last name of a path.
    filter = path: type:
      let base = baseNameOf (toString path); in
      !(type == "directory" && (base == "build" || base == ".cache"));
  };

  nativeBuildInputs = [ cmake ninja ];
  buildInputs = [ qt6.qtbase qt6.qtdeclarative ];

  dontWrapQtApps = true;
  cmakeFlags = [ (lib.cmakeFeature "INSTALL_QMLDIR" qt6.qtbase.qtQmlPrefix) ];
}
