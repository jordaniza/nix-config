{
  writeShellApplication,
  bash,
  appimage-run,
  coreutils,
  curl,
  desktop-file-utils,
  gnugrep,
  jq,
  openssl,
  wl-clipboard,
  wtype,
  xdg-utils,
}:
writeShellApplication {
  name = "wispup";
  runtimeInputs = [
    appimage-run
    coreutils
    curl
    desktop-file-utils
    gnugrep
    jq
    openssl
    wl-clipboard
    wtype
    xdg-utils
  ];
  text = ''
    exec ${bash}/bin/bash ${./install.sh} "$@"
  '';
}
