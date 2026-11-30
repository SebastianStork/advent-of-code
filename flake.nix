{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";

    inputs = {
      url = "git+ssh://git@github.com/SebastianStork/advent-of-code-inputs.git?shallow=1";
      flake = false;
    };
  };

  outputs =
    { nixpkgs, inputs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShellNoCC {
        shellHook = ''
          for source in "${inputs}"/*; do
            [ -d "$source" ] || continue
            year="''${source##*/}"
            [ -d "$year" ] || continue

            target="$year/inputs"
            if [ -e "$target" ] && [ ! -L "$target" ]; then
              printf 'Skipping %s: already exists and is not a symlink\n' "$target" >&2
              continue
            fi
            ln --symbolic --force --no-target-directory "$source" "$target"
          done
        '';
      };

      formatter.${system} = pkgs.nixfmt-tree;
    };
}
