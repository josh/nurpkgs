{ golink }:
golink.overrideAttrs (
  _finalAttrs: previousAttrs: {
    passthru = builtins.removeAttrs previousAttrs.passthru [ "updateScript" ];
  }
)
