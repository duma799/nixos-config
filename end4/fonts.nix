# The two fonts of the shell that nixpkgs lacks.
{
  lib,
  stdenvNoCC,
  fetchurl,
}:
let
  font =
    name: path: hash:
    fetchurl {
      inherit name hash;
      url = "https://raw.githubusercontent.com/google/fonts/d4eb04601981780781306966afb88e876652bab4/ofl/${path}";
    };
in
stdenvNoCC.mkDerivation {
  pname = "end4-fonts";
  version = "0-unstable-2026";
  dontUnpack = true;

  installPhase = ''
    install -Dm644 ${font "GoogleSansFlex.ttf" "googlesansflex/GoogleSansFlex%5BROND,opsz,slnt,wdth,wght%5D.ttf" "sha256-qax3B5iFfV6KxZPO1Csi5Ap8CM7Jgxn5Kw7Mwng6d7o="} $out/share/fonts/truetype/GoogleSansFlex.ttf
    install -Dm644 ${font "SpaceGrotesk.ttf" "spacegrotesk/SpaceGrotesk%5Bwght%5D.ttf" "sha256-rK1t4fyTQ29cDx9BN3Ue8E8a6jBj5wNlNZcP/PvXn3I="} $out/share/fonts/truetype/SpaceGrotesk.ttf
  '';

  meta.license = lib.licenses.ofl;
}
