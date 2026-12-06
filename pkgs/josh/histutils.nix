{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "histutils";
  version = "1.0.6";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "histutils";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ajtjjgRkVnl5q7iVFZvVbMw+57P0gP9wa+T+/K7sjik=";
  };

  cargoHash = "sha256-nr2Uqr32QLY2WKEDB53SD9NOZksMw5zHOcmtM6VF+F8=";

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
