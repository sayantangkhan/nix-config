#!/run/current-system/sw/bin/zsh

# Usage: all-update [--texlive]
#   --texlive  also update the separately pinned nixpkgs-texlive input (large download)
update_texlive=0
for arg in "$@"; do
	case $arg in
		--texlive) update_texlive=1 ;;
		-h|--help) echo "Usage: all-update [--texlive]"; exit 0 ;;
		*) echo "all-update: unknown option '$arg'" >&2; echo "Usage: all-update [--texlive]" >&2; exit 1 ;;
	esac
done

# Homebrew update
# Must run before the nix-darwin switch. The homebrew activation invokes
# "brew bundle --force-cleanup", a flag only newer brew versions understand,
# so letting brew go stale makes the switch itself fail.
echo "Updating Homebrew"
brew update
brew upgrade

# Nix update
echo "Updating nix"

FLAKE=/Users/sayantan/Sync/configs/nix-config
if (( update_texlive )); then
	echo "Including texlive update"
	nix flake update --flake $FLAKE
else
	# Update every flake input except the pinned nixpkgs-texlive
	echo "Excluding texlive update: to update it, run 'all-update --texlive'"
	inputs=(${(f)"$(nix flake metadata --json $FLAKE | jq -r '.locks.nodes.root.inputs | keys[] | select(. != "nixpkgs-texlive")')"})
	nix flake update --flake $FLAKE $inputs
fi
sudo nix run nix-darwin -- switch --flake /Users/sayantan/Sync/configs/nix-config
nix-collect-garbage -d


# Rust toolchain update
echo "Updating Rust toolchain"
rustup self update
rustup update

# Lean toolchain update
# elan is Lean's toolchain manager, the rustup equivalent. Guarded because it is
# installed per-machine outside nix, and is absent on some of them.
echo "Updating Lean toolchain"
if command -v elan >/dev/null 2>&1; then
	elan self update
#	elan update
else
	echo "elan not installed, skipping"
fi
