{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "execonnect-ingress";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "execonnect-ingress";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yM7j9pwFdaXXXbZVkaO5QENlnsZbyN9g2y3TsgwZjVs=";
  };

  vendorHash = "sha256-KBcK82FuV2jnB3Tbrw/gOa7F7fRu6KaSoueKnWh0900=";

  env.CGO_ENABLED = 0;
  ldflags = [
    "-s"
    "-w"
    "-X github.com/prometheus/common/version.Version=${finalAttrs.version}"
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=stable" ]; };

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
      command = "execonnect-ingress version";
      inherit (finalAttrs) version;
    };
  };

  meta = {
    description = "Kubernetes Ingress controller that publishes Services as exe.dev execonnect endpoints";
    homepage = "https://github.com/josh/execonnect-ingress";
    license = lib.licenses.mit;
    mainProgram = "execonnect-ingress";
  };
})
