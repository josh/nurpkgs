{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  runCommand,
}:
buildGoModule (finalAttrs: {
  pname = "wikidatabots";
  version = "0-unstable-2026-12-27";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "wikidatabots";
    rev = "6bd3602376dc71079f762247f17dae082ebec85c";
    hash = "sha256-aC2CtK5Lif+6UdYXYdTB5bYngOrcLAyOB8lbTR0C+ik=";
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
