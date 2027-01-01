{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  runCommand,
}:
buildGoModule (finalAttrs: {
  pname = "wikidatabots";
  version = "0-unstable-2026-12-31";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "wikidatabots";
    rev = "6e0520748c864999a78bd1460504122cacf3bcf8";
    hash = "sha256-q5k3M+Q0l/jMBo/YENzHwql1b1zKkRsK2JHepBrFXZA=";
  };

  vendorHash = "sha256-C4LApH+0IOfD6L/v83m4VrVL4L4TfIpv4XAx0zwC6Hk=";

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
