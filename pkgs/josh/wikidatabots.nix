{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  runCommand,
}:
buildGoModule (finalAttrs: {
  pname = "wikidatabots";
  version = "0-unstable-2026-12-24";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "wikidatabots";
    rev = "d7d0e40de01a80a70c5981a87e5024f45a1aa5ce";
    hash = "sha256-9BxZFGUOWEUzEqZo3KGo4TFK2f9O6AhUb4BDUvddpgk=";
  };

  vendorHash = "sha256-QEWx+gElV7YSDVCY+fjkOuocKujyeRVhTh+NXTeyJoc=";

  subPackages = [
    "cmd/wikidatabots-opencritic"
    "cmd/wikidatabots-tmdb"
  ];

  env.CGO_ENABLED = 0;
  ldflags = [
    "-s"
    "-w"
  ];

  doCheck = false;

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  passthru.tests = {
    help = runCommand "test-wikidatabots-help" { } ''
      ${finalAttrs.finalPackage}/bin/wikidatabots-opencritic -h
      ${finalAttrs.finalPackage}/bin/wikidatabots-tmdb -h
      touch $out
    '';
  };

  meta = {
    description = "Wikidata bots running under Josh404Bot";
    homepage = "https://github.com/josh/wikidatabots";
    license = lib.licenses.mit;
  };
})
