{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
  runCommand,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "tokyonight-extras";
  version = "4.14.1-unstable-2026-12-13";

  src = fetchFromGitHub {
    owner = "folke";
    repo = "tokyonight.nvim";
    rev = "d22bc9dfa46761758f9e6a92cec6b490a78f49f8";
    hash = "sha256-j8z5XEsnK8sGxwcMylE2VTs1dsX2N6BsI3z9Xsr1Z5w=";
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/tokyonight
    cp -R ./extras/* $out/share/tokyonight/

    runHook postInstall
  '';

  # The regex filters out upstream's rolling non-numeric "stable" tag, which
  # otherwise becomes the version base
  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version=branch=main"
      "--version-regex=v?([0-9].*)"
    ];
  };

  passthru.tests = {
    files = runCommand "test-tokyonight-extras-files" { } ''
      test -s ${finalAttrs.finalPackage}/share/tokyonight/alacritty/tokyonight_night.toml
      test -s ${finalAttrs.finalPackage}/share/tokyonight/kitty/tokyonight_night.conf
      test -s ${finalAttrs.finalPackage}/share/tokyonight/fish/tokyonight_night.fish
      touch $out
    '';
  };

  meta = {
    description = "Extra TokyoNight theme files for terminals and other applications";
    homepage = "https://github.com/folke/tokyonight.nvim";
    license = lib.licenses.asl20;
    platforms = lib.platforms.all;
  };
})
