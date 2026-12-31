# Google Sans, the interface font. nixpkgs only has it inside the collection of
# all Google fonts, which is a download of several gigabytes.
{
  lib,
  stdenvNoCC,
  fetchurl,
}:
let
  font =
    file: hash:
    fetchurl {
      name = "${file}.ttf";
      url = "https://raw.githubusercontent.com/google/fonts/d4eb04601981780781306966afb88e876652bab4/ofl/googlesans/${file}%5BGRAD,opsz,wght%5D.ttf";
      inherit hash;
    };
in
stdenvNoCC.mkDerivation {
  pname = "google-sans";
  version = "0-unstable-2026";
  dontUnpack = true;

  installPhase = ''
    install -Dm644 ${font "GoogleSans" "sha256-0Kh9g1qUS4tA0OgqVlG7WauXuTairu1ZRutX57KjqQo="} $out/share/fonts/truetype/GoogleSans.ttf
    install -Dm644 ${font "GoogleSans-Italic" "sha256-tmYqvSExytGySHUBSafytkT4cevMmvf+TNETXNKQttE="} $out/share/fonts/truetype/GoogleSans-Italic.ttf
  '';

  meta = {
    homepage = "https://fonts.google.com/specimen/Google+Sans";
    license = lib.licenses.ofl;
  };
}
