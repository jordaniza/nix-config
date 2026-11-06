{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  glibc,
  git,
  openssh,
}:
stdenvNoCC.mkDerivation rec {
  pname = "vars";
  version = "0.12.0";

  src = fetchurl {
    url = "https://github.com/vars-cli/vars/releases/download/v${version}/vars_linux_amd64.tar.gz";
    hash = "sha256-wl0gGJryj2iBjQirEhNJsJq25oJbUICGsP6IeHrd1RA=";
  };

  sourceRoot = ".";
  nativeBuildInputs = [autoPatchelfHook makeWrapper];
  buildInputs = [glibc];
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 vars "$out/bin/vars"
    install -Dm644 LICENSE "$out/share/licenses/vars/LICENSE"
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/vars" \
      --prefix PATH : ${lib.makeBinPath [git openssh]}
  '';

  meta = {
    description = "Encrypted store for project environment variables";
    homepage = "https://github.com/vars-cli/vars";
    license = lib.licenses.agpl3Only;
    mainProgram = "vars";
    platforms = ["x86_64-linux"];
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
  };
}
