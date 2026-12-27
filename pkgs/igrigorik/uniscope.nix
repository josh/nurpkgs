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
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "igrigorik";
    repo = "uniscope";
    tag = "v${finalAttrs.version}";
    hash = "sha256-oGa+luN6Y63TmGVz4Ow3R+noH7bW5Kv9ugmqdxnsxzk=";
  };

  cargoHash = "sha256-Oa7nt5/bBOFnAzJuAHJP+NG5guG4AUrnSo997QU0qDE=";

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
