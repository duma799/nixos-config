# Icons for the web apps and a few desktop apps that have none in Adwaita. They
# go into hicolor, where every icon theme falls back to.
{
  lib,
  stdenvNoCC,
  fetchurl,
}:
let
  papirus =
    file: hash:
    fetchurl {
      url = "https://raw.githubusercontent.com/PapirusDevelopmentTeam/papirus-icon-theme/20260801/Papirus/64x64/apps/${file}.svg";
      inherit hash;
    };

  # White logos, put on a colored tile below
  logo = file: color: hash: {
    inherit color;
    src = fetchurl {
      url = "https://raw.githubusercontent.com/simple-icons/simple-icons/13.0.0/icons/${file}.svg";
      inherit hash;
    };
  };

  icons = {
    youtube = papirus "youtube" "sha256-PENPsB/jKEo7goZr/cjHMUCvEuxHcYu1sSl+JZ9OuN8=";
    whatsapp = papirus "whatsapp" "sha256-pwBZqxbTDY9Zx3yOolUfHAO39kuVvd4/Uj1itmTOKKA=";
    netflix = papirus "netflix" "sha256-/hRw5RbJQBMuvxre87m4H8Ls/YqFa83bEUZ3MY/CxR8=";
    google-maps = papirus "google-maps" "sha256-0XcVu7xXFuY2dYbQz7JuJFT0i0bWQJZL1/Kpusr8O9k=";
    google-photos = papirus "google-photos" "sha256-eWcFTxj1c7PtnBHDvm/JfGjDYz1xUx+o1cWDeZvoqlY=";
    google-contacts = papirus "google-contacts" "sha256-HEOFABWN0j4e0Hiucw6GWMei6y7uP3iFpcOkVeqNjEo=";
    spotify = papirus "spotify-client" "sha256-GyV/RQlp1wgziJeJRG4ge54n93L8nj6ItezGc4vEam4=";
    utilities-terminal = papirus "utilities-terminal" "sha256-9nofr74aXF62JvJZ/dNTh4LRw9j/PUnwbDht53Ne59A=";
    utilities-system-monitor = papirus "utilities-system-monitor" "sha256-QB+5IamO2KWCUP3voGkEGa7aoaHIQe+mCetbbDY0+Q8=";
    help-browser = papirus "help-browser" "sha256-0z3OqtGPE1vvpU+mWrJdUM7O5kg6P4CDA96o/+MSUU8=";
    hwinfo = papirus "hwinfo" "sha256-lXZj/pMqiOcwKkBL54uLGg/tMD96oi3MCs328Ew2h5k=";
    preferences-desktop-emoticons = papirus "preferences-desktop-emoticons" "sha256-CdLO44c2senifS/peVveLuz212XKWsDC2wNyxQhUM/w=";
    preferences-system = papirus "utilities-tweak-tool" "sha256-51ELfwz+gi+6QinGIqdrC6tV/FsDfLT4Yw/mBTLEOG0=";
    applications-system = papirus "application-default-icon" "sha256-ot6WJqK4EGNeznJep/OxCYccGK4KBEQFNtMqx610Sp8=";
  };

  logos = {
    chatgpt = logo "openai" "#10a37f" "sha256-K0oE3cI5WyDRaGlNOFDOIFCnAsSgzetNizG5qXBIGow=";
    x = logo "x" "#000000" "sha256-vgOtv85KRsTkLq5e57XmdrWWJ/ol4VoxfkU7sYFT/18=";
    google-messages =
      logo "googlemessages" "#1a73e8"
        "sha256-ZJH9iXetJvGp/JBnQb+i6DJBz7QWW1SeWi+NdNUZb0E=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "app-icons";
  version = "20260801";

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    dir=$out/share/icons/hicolor/scalable/apps
    mkdir -p $dir
    ${lib.concatStrings (lib.mapAttrsToList (name: src: "cp ${src} $dir/${name}.svg\n") icons)}
    tile() {
      path=$(grep -o '<path[^>]*>' "$3")
      echo "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64'><rect x='4' y='4' width='56' height='56' rx='14' fill='$2'/><g transform='translate(16 16) scale(1.333)' fill='#fff'>$path</g></svg>" > "$dir/$1.svg"
    }
    ${lib.concatStrings (
      lib.mapAttrsToList (name: logo: "tile ${name} '${logo.color}' ${logo.src}\n") logos
    )}
    runHook postInstall
  '';

  meta.license = with lib.licenses; [
    gpl3Only # Papirus
    cc0 # Simple Icons
  ];
}
