{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
  runCommand,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "tokyonight-extras";
  version = "4.14.1-unstable-2026-11-29";

  src = fetchFromGitHub {
    owner = "folke";
    repo = "tokyonight.nvim";
    rev = "d8e9ca64c0b8e574051f14bf1486ecd12b81de89";
    hash = "sha256-St4visVKXjDxXBapCa8c+TomBbQps4EtkO3mDTyBUK0=";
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
