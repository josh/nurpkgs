{
  lib,
  buildGoModule,
  fetchFromGitea,
  nix-update-script,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "gitea-runner";
  version = "6.2.1";

  src = fetchFromGitea {
    domain = "gitea.com";
    owner = "gitea";
    repo = "runner";
    rev = "v${finalAttrs.version}";
    hash = "sha256-uUSr1cBFbY42ft7OpVz+lNUnwQumQYXBNHeBjMG8hD0=";
  };

  vendorHash = "sha256-CkWlFct1XpXqIOpA+Ccla1DshF6EvRcxLsqJDhTdsZg=";

  env.CGO_ENABLED = 0;
  subPackages = [ "." ];
  ldflags = [
    "-s"
    "-w"
    "-X gitea.com/gitea/runner/internal/pkg/ver.version=v${finalAttrs.version}"
  ];

  postInstall = ''
    mv $out/bin/runner $out/bin/gitea-runner
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=stable" ]; };

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = "v${finalAttrs.version}";
  };

  meta = {
    description = "Runner for Gitea Actions";
    homepage = "https://gitea.com/gitea/runner";
    changelog = "https://gitea.com/gitea/runner/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "gitea-runner";
  };
})
