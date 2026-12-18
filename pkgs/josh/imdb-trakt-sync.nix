{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "imdb-trakt-sync";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "imdb-trakt-sync";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TZrm1v7W7Ecju8dIfS8tWK6iusfm8Mo0phExp6uwzwQ=";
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
      command = "imdb-trakt-sync -version";
      inherit (finalAttrs) version;
    };
  };

  meta = {
    description = "Sync IMDb watchlist and ratings to Trakt";
    homepage = "https://github.com/josh/imdb-trakt-sync";
    license = lib.licenses.mit;
    mainProgram = "imdb-trakt-sync";
  };
})
