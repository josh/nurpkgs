{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "trakt-export";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "trakt-export";
    tag = "v${finalAttrs.version}";
    hash = "sha256-C1LXFdpLYcK5bOIp95rGcSXmSrd47eHhXs9/OkL5vac=";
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
      command = "trakt-export -version";
      inherit (finalAttrs) version;
    };
  };

  meta = {
    description = "Export Trakt data";
    homepage = "https://github.com/josh/trakt-export";
    license = lib.licenses.mit;
    mainProgram = "trakt-export";
  };
})
