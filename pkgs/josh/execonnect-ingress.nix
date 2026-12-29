{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "execonnect-ingress";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "execonnect-ingress";
    tag = "v${finalAttrs.version}";
    hash = "sha256-JOCRDQbymuCv7+VqqAHJqC6Gi/YfEG24r9gTWrsDELk=";
  };

  vendorHash = "sha256-2IvifZztnz1ggCL89U4Cr9pT4U5uT/f/AVj+bJe7yzY=";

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
