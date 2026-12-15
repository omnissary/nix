{ marker }:

let
  inherit (import ./config.nix) mkDerivation;
in
mkDerivation {
  name = "partial-output-checks";
  outputs = [
    "out"
    "lib"
  ];
  __structuredAttrs = true;
  outputChecks.lib = {
    allowedReferences = [ "out" ];
    allowedRequisites = [
      "out"
      "lib"
    ];
    disallowedReferences = [ "out" ];
    disallowedRequisites = [ "out" ];
  };
  inherit marker;
  buildCommand = ''
    echo out > "''${outputs[out]}"
    if [[ -f "$marker" ]]; then
      echo "''${outputs[out]}" > "''${outputs[lib]}"
    else
      echo lib > "''${outputs[lib]}"
    fi
  '';
}
