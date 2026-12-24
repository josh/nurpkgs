{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "histutils";
  version = "1.0.7";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "histutils";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QjBtEudq1iEb5+JLfWQwMr3qSCuefSRsi/ANda6DXbQ=";
  };

  cargoHash = "sha256-EQwjkgUD5K9VnIAJA8OPUjDjoKp4V2AQqdYvMA+941E=";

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
