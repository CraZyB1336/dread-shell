{ stdenvNoCC }:
stdenvNoCC.mkDerivation {
  pname = "dread-icons";
  version = "0.1.0";
  src = ../assets/icons;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/icons
    cp -r dread $out/share/icons/
    runHook postInstall
  '';
}