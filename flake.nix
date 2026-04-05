{
  description = "Toolchain Bento / wOPL installable";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      
      # On crée un regroupement de tes outils (buildEnv)
      ps2-tools = pkgs.buildEnv {
        name = "ps2-tools";
        paths = with pkgs; [
          bash
          bash-completion
          genromfs
          git
          (python3.withPackages (ps: with ps; [ python west ]))
          # Ajoute ici d'autres outils si besoin
        ];
      };
    in
    {
      # 1. Pour "nix profile install ."
      packages.${system}.default = ps2-tools;

      # 2. Pour "nix develop" (on garde la compatibilité)
      devShells.${system}.default = pkgs.mkShell {
        inherit (ps2-tools) buildInputs;
        shellHook = ''
          echo "--- Environnement de dev wOPL (Flake) ---"
        '';
      };
    };
}