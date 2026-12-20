#!/bin/bash

set -euo pipefail

base_url="https://raw.githubusercontent.com/MrM11235dev/custom_binaries/main/bin"
# Preset BINS (e.g. BINS="aes_crypt") installs only those.
BINS="${BINS:-workspace-create aes_crypt custom_dbt_run linting_dbt_models}"
target_dir="$HOME/.local/bin"

mkdir -p "$target_dir"

for bin_name in $BINS; do
	# Stage in the target dir so the final mv is an atomic rename on the same filesystem.
	tmp=$(mktemp "$target_dir/.$bin_name.XXXXXX")
	trap 'rm -f "$tmp"' EXIT

	echo "Downloading $bin_name..."
	curl -fsSL "$base_url/$bin_name" -o "$tmp"

	# Make sure we fetched a script and not an HTML error page.
	if ! head -n 1 "$tmp" | grep -q '^#!'; then
		echo "install: downloaded $bin_name is not a script, aborting" >&2
		exit 1
	fi

	chmod 755 "$tmp"
	mv "$tmp" "$target_dir/$bin_name"
	echo "Installed $bin_name to $target_dir/$bin_name"
done
trap - EXIT

case ":$PATH:" in
	*":$target_dir:"*) ;;
	*)
		echo ""
		echo "$target_dir is not on your PATH. Add it with:"
		echo "  echo 'export PATH=\"$target_dir:\$PATH\"' >> ~/.zshrc && exec zsh"
		echo ""
		;;
esac

for bin_name in $BINS; do
	"$target_dir/$bin_name" --version
done
