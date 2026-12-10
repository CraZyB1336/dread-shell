{ lib, stdenv, cmake, ninja, qt6 }:
stdenv.mkDerivation {
  pname = "dread-plugin";
  version = "0.1.0";

  src = lib.cleanSource ../plugins;

  nativeBuildInputs = [ cmake ninja ];
  buildInputs = [ qt6.qtbase qt6.qtdeclarative ];

  dontWrapQtApps = true;
  cmakeFlags = [ (lib.cmakeFeature "INSTALL_QMLDIR" qt6.qtbase.qtQmlPrefix) ];
}
