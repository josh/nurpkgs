{
  lib,
  rustPlatform,
  fetchFromGitHub,

  aws-lc,
  cacert,
  pkg-config,
  zstd,

  nix-update-script,
  testers,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "uniscope";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "igrigorik";
    repo = "uniscope";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zGKGRAYF3/0rG5UrXvn2tY2lM1DWW2TaaAm9yx0QXDk=";
  };

  cargoHash = "sha256-jTnVwUe5/S2oMzbRegIwnJmyjHGXSo5RFtcVCo/rtRA=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    aws-lc
    zstd
  ];
  nativeCheckInputs = [ cacert ];

  # Tests run a mock controller on localhost
  __darwinAllowLocalNetworking = true;

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=stable" ]; };

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
      inherit (finalAttrs) version;
    };
  };

  meta = {
    description = "Read-only flight recorder and differential-diagnosis CLI for UniFi Wi-Fi";
    homepage = "https://github.com/igrigorik/uniscope";
    changelog = "https://github.com/igrigorik/uniscope/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "uniscope";
    platforms = lib.platforms.unix;
  };
})
