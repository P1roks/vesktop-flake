{
  lib,
  appimageTools,
  fetchurl,
}:
let
  # Upstream publishes x86_64 AppImages (arm64 as a separate asset); bump
  # both fields together (.github/workflows/update.yml does this automatically).
  pname = "vesktop";
  version = "1.7.2";

  src = fetchurl {
    url = "https://github.com/Vencord/Vesktop/releases/download/v${version}/Vesktop-${version}.AppImage";
    hash = "sha256-elu+Em6FjDJfTyQ1ZxTbGpjLeSQFBWZas+pFS9j5/0I=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    # Desktop entry shipped inside the AppImage, repointed at our wrapper.
    install -Dm644 ${appimageContents}/vesktop.desktop $out/share/applications/vesktop.desktop
    substituteInPlace $out/share/applications/vesktop.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=vesktop'

    # Upstream ships a single scalable icon.
    install -Dm644 \
      ${appimageContents}/usr/share/icons/hicolor/scalable/apps/vesktop.svg \
      $out/share/icons/hicolor/scalable/apps/vesktop.svg

    # Wayland opt-in, mirroring nixpkgs' electron wrapper semantics: with
    # NIXOS_OZONE_WL set in a Wayland session, run native Wayland with
    # decorations + IME. Without these flags Electron defaults to X11
    # whenever DISPLAY exists -- and under XWayland, Discord screen
    # sharing renders a black screen.
    mv $out/bin/vesktop $out/bin/vesktop-fhs
    cat > $out/bin/vesktop <<'WRAPPER'
    #!/usr/bin/env bash
    args=()
    if [ -n "''${NIXOS_OZONE_WL:-}" ] && [ -n "''${WAYLAND_DISPLAY:-}" ]; then
      args+=(--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true)
    fi
    exec @out@/bin/vesktop-fhs "''${args[@]}" "$@"
    WRAPPER
    substituteInPlace $out/bin/vesktop --replace-fail @out@ "$out"
    chmod +x $out/bin/vesktop
  '';

  meta = {
    description = "Vesktop is a custom Discord desktop app (wrapped upstream AppImage)";
    homepage = "https://github.com/Vencord/Vesktop";
    downloadPage = "https://github.com/Vencord/Vesktop/releases";
    license = lib.licenses.gpl3Only;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
