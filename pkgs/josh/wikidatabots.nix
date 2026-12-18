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
    rev = "4dce691140f185a6ccc0d1949a0143fedd4a3e7f";
    hash = "sha256-mWQDk60Iw2Hobg/GMU3oQwaQI36aBgaomF+UXLPCIvE=";
  };

  vendorHash = "sha256-nVnSKgg6hfFHEixVjhbK8r+UtXlOe181KZWWfkHXWYo=";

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
