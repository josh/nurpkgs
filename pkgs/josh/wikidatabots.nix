{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  runCommand,
}:
buildGoModule (finalAttrs: {
  pname = "wikidatabots";
  version = "0-unstable-2026-12-17";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "wikidatabots";
    rev = "e895cbcbc5eaa006cb5083cc323ca0aef083e3f9";
    hash = "sha256-gNyGNsu8FTtz1RMMgj9XhWqxDWUk+uU4oeajKMGUnNA=";
  };

  vendorHash = "sha256-h2tqpjELSRsBDzpAryQ1VnH4FgWLxY+s1ZWkqngXo6o=";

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
