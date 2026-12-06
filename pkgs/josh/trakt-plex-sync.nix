{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "trakt-plex-sync";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "trakt-plex-sync";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VcbYSmldShW6sbbaHevjeVJ0e0W90e/rFfO2nQXaro4=";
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
      command = "trakt-plex-sync -version";
      inherit (finalAttrs) version;
    };
  };

  meta = {
    description = "Sync Trakt history to Plex library";
    homepage = "https://github.com/josh/trakt-plex-sync";
    license = lib.licenses.mit;
    mainProgram = "trakt-plex-sync";
  };
})
