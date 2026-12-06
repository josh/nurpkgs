{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
  runCommand,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rose-pine-kitty";
  version = "0-unstable-2026-12-06";

  src = fetchFromGitHub {
    owner = "rose-pine";
    repo = "kitty";
    rev = "d254b3c5a119ab4cc9ded9cb9f72260c8fa88016";
    hash = "sha256-HD3083+oRLuOu1xkHlaUpuF1pS69tYx98wXHdPyEH9I=";
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/kitty
    cp ./dist/*.conf $out/share/kitty/

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  passthru.tests = {
    files = runCommand "test-rose-pine-kitty-files" { } ''
      test -s ${finalAttrs.finalPackage}/share/kitty/rose-pine.conf
      test -s ${finalAttrs.finalPackage}/share/kitty/rose-pine-moon.conf
      test -s ${finalAttrs.finalPackage}/share/kitty/rose-pine-dawn.conf
      touch $out
    '';
  };

  meta = {
    description = "Soho vibes for kitty";
    homepage = "https://github.com/rose-pine/kitty";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
})
