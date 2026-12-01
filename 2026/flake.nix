{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      roc = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
        pname = "roc";
        version = "0.1.0";
        src = pkgs.fetchurl {
          url = "https://github.com/roc-lang/roc/releases/download/${finalAttrs.version}/roc-linux_x86_64-${finalAttrs.version}.tar.gz";
          hash = "sha256-QPPkP3YtvxhZcgFzmm9kW63NBe2/nqNTgFxUU6kzbP0=";
        };

        dontConfigure = true;
        dontBuild = true;
        dontStrip = true;
        nativeBuildInputs = [ pkgs.makeWrapper ];

        installPhase = ''
          runHook preInstall
          install -Dm755 roc "$out/bin/roc"
          install -Dm644 LICENSE "$out/share/licenses/roc/LICENSE"
          install -Dm644 legal_details "$out/share/doc/roc/legal_details"
          runHook postInstall
        '';

        postFixup = ''
          wrapProgram "$out/bin/roc" --prefix PATH : ${
            pkgs.lib.makeBinPath [
              pkgs.coreutils
              pkgs.stdenv.cc
            ]
          }
        '';
      });
    in
    {
      devShells.${system}.roc = pkgs.mkShellNoCC { packages = [ roc ]; };
    };
}
