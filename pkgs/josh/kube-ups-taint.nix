{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "kube-ups-taint";
  version = "0.1.4";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "kube-ups-taint";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VgY/XetCNO33BFn7hTWJ4F8cd0AmRanr2VOP8IoNz30=";
  };

  vendorHash = "sha256-XPQDcnMFz+Q1vlCHhWGU6E9GVCDN1UM5UNkGxJTGJ5k=";

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=stable" ]; };

  meta = {
    description = "Kubernetes controller that taints nodes when their UPS goes on battery";
    homepage = "https://github.com/josh/kube-ups-taint";
    license = lib.licenses.mit;
    mainProgram = "kube-ups-taint";
    platforms = lib.platforms.linux;
  };
})
