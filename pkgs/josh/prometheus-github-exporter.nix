{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "prometheus-github-exporter";
  version = "1.4.8";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "github_exporter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1kMMV2WLoyt1SNVVJSNJ4I8d7feHO9z4jsQ++MZJK1Y=";
  };

  vendorHash = "sha256-SsziknY4WezI+kGhY+c5Sfx/4J5YC8Wtg4/RIdH8m9Y=";

  env.CGO_ENABLED = 0;
  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  postInstall = lib.strings.optionalString stdenv.hostPlatform.isLinux ''
    substituteInPlace ./systemd/*.service --replace-fail /usr/bin/github_exporter $out/bin/github_exporter
    install -D --mode=0444 --target-directory $out/lib/systemd/system ./systemd/*
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=stable" ]; };

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
      inherit (finalAttrs) version;
    };

  };

  meta = {
    description = "Prometheus exporter for GitHub metrics";
    homepage = "https://github.com/josh/github_exporter";
    license = lib.licenses.mit;
    mainProgram = "github_exporter";
  };
})
