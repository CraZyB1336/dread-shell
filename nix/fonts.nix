{ stdenvNoCC }:
stdenvNoCC.mkDerivation {
  pname = "dread-fonts";
  version = "0.1.0";
  src = ../assets/fonts;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    find -type f \( -iname '*.ttf' -o -iname '*.otf' \) \
      -exec install -Dm644 -t $out/share/fonts/dread {} +
    runHook postInstall
  '';
}
