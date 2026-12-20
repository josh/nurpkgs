{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "imdb-data";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "imdb-data";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kVHTX4iSekHj+Fax3s+keFk4dA9oc5yWVYmqF4W6e50=";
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
      command = "imdb-data -version";
      inherit (finalAttrs) version;
    };
  };

  meta = {
    description = "Export your IMDb watchlist, ratings and lists as CSV";
    homepage = "https://github.com/josh/imdb-data";
    license = lib.licenses.mit;
    mainProgram = "imdb-data";
  };
})
