#!/run/current-system/sw/bin/zsh

# Update every flake input except nixpkgs-texlive (bump that with all-update --texlive)
FLAKE=/Users/sayantan/Sync/configs/nix-config
inputs=(${(f)"$(nix flake metadata --json $FLAKE | jq -r '.locks.nodes.root.inputs | keys[] | select(. != "nixpkgs-texlive")')"})
nix flake update --flake $FLAKE $inputs
sudo nix run nix-darwin -- switch --flake /Users/sayantan/Sync/configs/nix-config
nix-collect-garbage -d
