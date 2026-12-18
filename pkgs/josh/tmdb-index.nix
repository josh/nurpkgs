{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "tmdb-index";
  version = "1.2.1-unstable-2026-12-18";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "tmdb-index";
    rev = "b91cdb786f2a42c7f64722718ef682418bc2f680";
    hash = "sha256-BKi0y6Pfgm7W5LU0eYBpCqYEVQckTxye9evIQTq7ERY=";
  };

  vendorHash = "sha256-nVnSKgg6hfFHEixVjhbK8r+UtXlOe181KZWWfkHXWYo=";

  env.CGO_ENABLED = 0;
  ldflags = [
    "-s"
    "-w"
  ];

  # Tests call the TMDB API.
  doCheck = false;

  # TODO: Use --version=stable once v2.0.0 is tagged
  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
      command = "tmdb-index -version";
      version = "1.2.1";
    };
  };

  meta = {
    description = "Compact TMDB external ID index";
    homepage = "https://github.com/josh/tmdb-index";
    license = lib.licenses.mit;
    mainProgram = "tmdb-index";
    platforms = lib.platforms.all;
  };
})
