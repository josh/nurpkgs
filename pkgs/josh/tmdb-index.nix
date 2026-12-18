{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "tmdb-index";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "tmdb-index";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nFdfNfTYHaysV0X+XAuaIlKMW4GdA5CFbKoppcUher8=";
  };

  vendorHash = "sha256-nVnSKgg6hfFHEixVjhbK8r+UtXlOe181KZWWfkHXWYo=";

  env.CGO_ENABLED = 0;
  ldflags = [
    "-s"
    "-w"
  ];

  # Tests call the TMDB API.
  doCheck = false;

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=stable" ]; };

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
      command = "tmdb-index -version";
      inherit (finalAttrs) version;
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
