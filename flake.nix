{
  inputs = {
    utils.url = "github:numtide/flake-utils";
  };
  outputs = { self, nixpkgs, utils }: utils.lib.eachDefaultSystem (system:
    let
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShell = pkgs.mkShell {
        buildInputs = with pkgs; [];
      };
      defaultPackage = pkgs.stdenv.mkDerivation {
        pname = "curlutils";
        version = "0.0.0";
        src = ./.;
        skipUnpack = true;
        installPhase = ''
          mkdir -p $out/bin;
          cp -r $src/bin/* $out/bin/;
          chmod +x $out/bin/*;
        '';
      };
    }
  );
}
