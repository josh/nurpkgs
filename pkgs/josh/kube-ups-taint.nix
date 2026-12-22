{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "kube-ups-taint";
  version = "0.1.5";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "kube-ups-taint";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Bcn0Hmaf69PiZl+4F6ra/dP4knRlY4NRdqz//6XjUoI=";
  };

  vendorHash = "sha256-BL6YSswoYDFBbprMVUoRU7unRrqXQzYat/WZ3ZzRB4A=";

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
