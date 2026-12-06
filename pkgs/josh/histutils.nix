{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "histutils";
  version = "1.0.5";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "histutils";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UkNzusqpaKo8y9puCVQRg1OxSTBits/QORg2/e89VF0=";
  };

  cargoHash = "sha256-1PI8Njx95hEg3+3fQ1/uxEAVGu0pIE9SdaH+0hfuApU=";

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=stable" ]; };

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
      inherit (finalAttrs) version;
    };
  };

  meta = {
    description = "Import, export or merge zsh or fish history files";
    homepage = "https://github.com/josh/histutils";
    license = lib.licenses.mit;
    mainProgram = "histutils";
    platforms = lib.platforms.all;
  };
})
