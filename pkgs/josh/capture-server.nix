{
  lib,
  swiftPackages,

  fetchFromGitHub,

  sqlite,
  swift,
  swiftpm,

  nix-update-script,
  runCommand,
}:
swiftPackages.stdenv.mkDerivation (finalAttrs: {
  pname = "capture-server";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "capture-server";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sGWb4EmTtjKbEUYEcVNxtPFRe0GpXVF1kEBMBLtDRnM=";
  };

  nativeBuildInputs = [
    swift
    swiftpm
  ];

  # The package's CSQLite module includes <sqlite3.h>; nixpkgs' Apple SDK has none.
  buildInputs = [
    sqlite
  ];

  swiftpmDeps = swiftPackages.fetchSwiftPMDeps {
    inherit (finalAttrs) pname version src;
    hash = "sha256-TVkCrv3wyN06hMKWoYaS1Epz1Ao7rfP3LHiLxn8ClUQ=";
  };

  installPhase = ''
    runHook preInstall
    install -Dm755 .build/release/capture-server $out/bin/capture-server
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=stable" ]; };

  passthru.tests = {
    help = runCommand "test-capture-server-help" { nativeBuildInputs = [ finalAttrs.finalPackage ]; } ''
      capture-server --help
      touch $out
    '';
  };

  meta = {
    description = "Capture server with GraphQL, MCP, and metrics";
    homepage = "https://github.com/josh/capture-server";
    license = lib.licenses.mit;
    mainProgram = "capture-server";
    platforms = lib.platforms.darwin;
  };
})
