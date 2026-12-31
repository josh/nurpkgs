{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "trakt-data";
  version = "0.3.0";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "trakt-data";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hahNfymjd/vyMfR/wfY13NvO8FXVsh9RiWYffk34uPU=";
  };

  vendorHash = null;

  env.CGO_ENABLED = 0;
  ldflags = [
    "-s"
    "-w"
  ];

  doCheck = false;

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=stable" ]; };

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
      command = "trakt-data -version";
      inherit (finalAttrs) version;
    };
  };

  meta = {
    description = "Export Trakt data";
    homepage = "https://github.com/josh/trakt-data";
    license = lib.licenses.mit;
    mainProgram = "trakt-data";
  };
})
