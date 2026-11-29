{
  lib,
  swiftPackages,
  fetchFromGitHub,
  swift,
  swiftpm,
  nix-update-script,
  runCommand,
}:
swiftPackages.stdenv.mkDerivation (finalAttrs: {
  pname = "apple-contacts-server";
  version = "0.1.1";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "apple-contacts-server";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ub1javxXmfRe0GrNeq2BX1mrnXJ9TfpqquZ3s5SdBug=";
  };

  nativeBuildInputs = [
    swift
    swiftpm
  ];

  swiftpmDeps = swiftPackages.fetchSwiftPMDeps {
    inherit (finalAttrs) pname version src;
    hash = "sha256-uNR/y6m68WrtalN7U+n4U20vmixhRhAPNnUdBjNHIY8=";
  };

  installPhase = ''
    runHook preInstall
    install -Dm755 .build/release/apple-contacts-server $out/bin/apple-contacts-server
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=stable" ]; };

  passthru.tests = {
    help =
      runCommand "test-apple-contacts-server-help" { nativeBuildInputs = [ finalAttrs.finalPackage ]; }
        ''
          apple-contacts-server --help
          touch $out
        '';
  };

  meta = {
    description = "macOS Contacts server with GraphQL, MCP, and metrics";
    homepage = "https://github.com/josh/apple-contacts-server";
    license = lib.licenses.mit;
    mainProgram = "apple-contacts-server";
    platforms = lib.platforms.darwin;
    broken = lib.strings.versionOlder swift.version "6.2";
  };
})
