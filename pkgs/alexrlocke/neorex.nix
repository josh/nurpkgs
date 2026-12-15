{
  lib,
  stdenv,
  fetchFromGitHub,
  zig_0_17,
  nix-update-script,
  runCommand,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "neorex";
  version = "0.3.2-unstable-2026-12-15";

  src = fetchFromGitHub {
    owner = "alexrlocke";
    repo = "neorex";
    rev = "52958c48a828e0fb5620254671d58686388797e5";
    hash = "sha256-TqNHF6kg/yaRsiw9HdAmHXueTOz9iQ6fqmKMfbccySo=";
  };

  nativeBuildInputs = [
    zig_0_17.hook
  ];

  # Upstream tests need git, ripgrep, a writable HOME and a git checkout
  doCheck = false;

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  passthru.tests = {
    help = runCommand "test-neorex-help" { nativeBuildInputs = [ finalAttrs.finalPackage ]; } ''
      neorex help
      touch $out
    '';
  };

  meta = {
    description = "Rex-native frontend for Neovim";
    homepage = "https://github.com/alexrlocke/neorex";
    license = lib.licenses.mit;
    platforms = lib.platforms.darwin;
    mainProgram = "neorex";
  };
})
