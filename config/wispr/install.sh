#!/usr/bin/env bash
# Install or update Wispr Flow for the current user without launching it.
set -euo pipefail

die() {
	printf 'wispr: %s\n' "$*" >&2
	exit 1
}

(($# == 0 && EUID != 0)) || die 'Run as your user without arguments'
[[ $(uname -sm) == 'Linux x86_64' ]] || die 'Requires x86_64 Linux'

# Check the installer, launcher and Wayland paste tools before writing files.
for cmd in curl jq openssl sha256sum base64 \
	appimage-run wtype wl-copy \
	update-desktop-database xdg-mime; do
	command -v "$cmd" >/dev/null || die "Missing $cmd"
done

base=https://dl.wisprflow.com/wispr-flow/linux/x64
data=${XDG_DATA_HOME:-"$HOME/.local/share"}
root=$data/wispr-flow
image=$root/WisprFlow.AppImage
state=${XDG_STATE_HOME:-"$HOME/.local/state"}/wispr-flow
bin=$HOME/.local/bin
launcher=$bin/wispr-flow
desktop=$data/applications/ai.wispr.Flow.desktop

# These paths are embedded in the generated shell and desktop files.
[[ $HOME =~ ^/[a-zA-Z0-9_./-]+$ && $data =~ ^/[a-zA-Z0-9_./-]+$ ]] || die 'Unsupported path'

# Keep the original marker so updates recognize files we created.
for path in "$launcher" "$desktop"; do
	if [[ -e $path || -L $path ]]; then
		[[ -f $path && ! -L $path ]] && grep -Fxq '# Managed by wispr/install.sh' "$path" ||
			die "Refusing to overwrite $path"
	fi
done

# Keep the download on the same filesystem for atomic replacement.
[[ ! -L $root/current && ! -L $image ]] || die 'Unexpected symlink in installation'
mkdir -p "$root"
work=$(mktemp -d "$root/.install.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

fetch() {
	curl -q -fsSL --proto '=https' --proto-redir '=https' --retry 2 -o "$2" "$1"
}

field() {
	jq -er --arg k "$1" '.[$k] | strings | select(length > 0)' "$work/feed"
}

fetch "$base/latest.json" "$work/feed"
version=$(field version)
url=$(field url)
hash=$(field sha256 | tr A-F a-f)

[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && $hash =~ ^[0-9a-f]{64}$ ]] || die 'Bad release'
[[ $url == "WisprFlow-$version-x64.AppImage" ]] || die 'Unexpected release filename'

# Wispr signs these fields in this exact order, including the final newline.
printf 'wispr-flow-linux-update-v1\narch=x64\nversion=%s\nurl=%s\nsha256=%s\n' \
	"$version" "$url" "$hash" >"$work/message"
field signature | base64 -d >"$work/signature"

verify() {
	printf '%s\n' '-----BEGIN PUBLIC KEY-----' "$1" '-----END PUBLIC KEY-----' >"$work/key"
	openssl pkeyutl -verify -pubin -inkey "$work/key" -rawin \
		-in "$work/message" -sigfile "$work/signature" >/dev/null 2>&1
}

# Try the vendor's primary Ed25519 key, then its offline backup.
verify MCowBQYDK2VwAyEAwjuFOxA9xGRHOuuH22w4OECjO+KCW5vAssjJ3wVQ4d4= ||
	verify MCowBQYDK2VwAyEAdtOefxgGsjyKjjPtoy8G0bZ/rtAtOB5lkofYFblT4Lk= ||
	die 'Release signature verification failed'

# A matching signed checksum also recognizes an in-app update.
installed=""
if [[ -e $image ]]; then
	[[ -f $image ]] || die 'Expected a regular AppImage'
	installed=$(sha256sum <"$image")
	if [[ $installed != "$hash  -" ]]; then
		# Only replace an older release whose bytes still match our record.
		read -r old digest <"$state/release" || die 'No verified version record'
		[[ $old =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && $installed == "$digest  -" ]] ||
			die 'Unknown installed release'
		printf '%s\n' "$old" "$version" | sort -VCu || die 'Refusing downgrade or changed release'
	fi
fi

if [[ $installed != "$hash  -" ]]; then
	fetch "$base/$url" "$work/WisprFlow.AppImage"
	(
		cd "$work" && printf '%s  WisprFlow.AppImage\n' "$hash" | sha256sum -c -
	)
	chmod 755 "$work/WisprFlow.AppImage"
	mv -fT "$work/WisprFlow.AppImage" "$image"
fi

# Store version metadata separately so the vendor's install directory stays flat.
mkdir -p "$state"
printf '%s %s\n' "$version" "$hash" >"$work/release"
mv -fT "$work/release" "$state/release"

mkdir -p "$bin" "$data/applications"

# Forward arguments such as wispr-flow:// links when the launcher runs.
cat >"$work/launcher" <<EOF
#!/usr/bin/env bash
# Managed by wispr/install.sh
exec appimage-run "$image" "\$@"
EOF
chmod 755 "$work/launcher"

cat >"$work/desktop" <<EOF
[Desktop Entry]
# Managed by wispr/install.sh
Type=Application
Name=Wispr Flow
Exec="$launcher" %u
Icon=audio-input-microphone
StartupWMClass=wispr-flow
MimeType=x-scheme-handler/wispr-flow;
Terminal=false
Categories=Utility;
EOF

mv -fT "$work/launcher" "$launcher"
mv -fT "$work/desktop" "$desktop"

update-desktop-database "$data/applications"
xdg-mime default ai.wispr.Flow.desktop x-scheme-handler/wispr-flow
printf 'Installed Wispr Flow %s\n' "$version"
