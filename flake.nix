{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";

    inputs = {
      url = "git+ssh://git@github.com/SebastianStork/advent-of-code-inputs.git?shallow=1";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      inputs,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShellNoCC {
        packages = [ pkgs.stow ];
        shellHook = ''
          mkdir --parents .nix/inputs
          ln --symbolic --force --no-dereference "${inputs}" .nix/inputs/package-src
          stow --dir=.nix/inputs --target=./. --restow package-src
        '';
      };

      formatter.${system} = pkgs.nixfmt-tree;
    };
}
