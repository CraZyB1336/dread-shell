{ lib, stdenv, cmake, ninja, qt6 }:
stdenv.mkDerivation {
  pname = "dread-plugin";
  version = "0.1.0";

  # Drop the local dev build tree and clangd index; a stale CMakeCache.txt in
  # plugins/build breaks configurePhase when the source is copied verbatim.
  src = lib.cleanSourceWith {
    name = "dread-plugin-source";
    src = lib.cleanSource ../plugins;
    filter = path: type:
      let base = baseNameOf (toString path); in
      !(type == "directory" && (base == "build" || base == ".cache"));
  };

  nativeBuildInputs = [ cmake ninja ];
  buildInputs = [ qt6.qtbase qt6.qtdeclarative ];

  dontWrapQtApps = true;
  cmakeFlags = [ (lib.cmakeFeature "INSTALL_QMLDIR" qt6.qtbase.qtQmlPrefix) ];
}
