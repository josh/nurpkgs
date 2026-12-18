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
  pname = "apple-messages-server";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "apple-messages-server";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wN8I49tXE9PAjF0AJwCx1E+ZpXK6QxegcVLb+58Eiaw=";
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
    hash = "sha256-7R8A17z7zkUWqjoUD/vLMmwI9fdi5pcYIrcDn1h8Jc4=";
  };

  installPhase = ''
    runHook preInstall
    install -Dm755 .build/release/apple-messages-server $out/bin/apple-messages-server
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=stable" ]; };

  passthru.tests = {
    help =
      runCommand "test-apple-messages-server-help" { nativeBuildInputs = [ finalAttrs.finalPackage ]; }
        ''
          apple-messages-server --help
          touch $out
        '';
  };

  meta = {
    description = "macOS Messages server with GraphQL, MCP, and metrics";
    homepage = "https://github.com/josh/apple-messages-server";
    license = lib.licenses.mit;
    mainProgram = "apple-messages-server";
    platforms = lib.platforms.darwin;
  };
})
