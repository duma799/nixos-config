{
  lib,
  stdenvNoCC,
  fetchurl,
  zstd,
  installShellFiles,
}:
stdenvNoCC.mkDerivation rec {
  pname = "grok-cli";
  version = "1.0.122";

  src = fetchurl {
    url = "https://x.ai/cli/grok-${version}-linux-aarch64.zst";
    hash = "sha256-yqcbnCJ94PwH3lbFhuDXrm3bSOCwXx3bB6aZ5bQmR28=";
  };

  nativeBuildInputs = [
    zstd
    installShellFiles
  ];

  dontUnpack = true;
  dontStrip = true;
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    zstd -q -d $src -o $out/bin/grok
    chmod +x $out/bin/grok
    ln -s grok $out/bin/gork
    runHook postInstall
  '';

  postInstall = ''
    export HOME=$TMPDIR
    for sh in bash zsh fish; do
      $out/bin/grok completions $sh > grok.$sh 2>/dev/null || rm -f grok.$sh
    done
    for f in grok.*; do installShellCompletion "$f"; done
  '';

  meta = {
    description = "Grok Build: xAI's coding agent CLI";
    homepage = "https://x.ai/cli";
    license = lib.licenses.unfree;
    platforms = [ "aarch64-linux" ];
    mainProgram = "grok";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
