#!/usr/bin/env sh
set -e
# current releases live on downloads.apache.org, superseded ones only on archive.apache.org
MIRRORS="https://downloads.apache.org https://archive.apache.org/dist"

TMPDIR_DL=$(mktemp -d)
trap 'rm -rf "$TMPDIR_DL"' EXIT INT TERM

dl_ver() {
    ver=$1
    file="apache-druid-${ver}-bin.tar.gz.sha512"
    lsum="${TMPDIR_DL}/${file}"
    url=
    for mirror in $MIRRORS; do
        candidate="${mirror}/druid/${ver}/${file}"
        if curl -fsSL --proto '=https' --tlsv1.2 -o "$lsum" "$candidate" 2>/dev/null; then
            url=$candidate
            break
        fi
    done
    if [ -z "$url" ]; then
        echo "no checksum file found for druid ${ver} (${file})" >&2
        exit 1
    fi
    sum=$(awk 'NR==1 {print $1}' "$lsum")
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{128}$'; then
        echo "invalid sha512 for druid ${ver} from ${url}: '${sum}'" >&2
        exit 1
    fi
    printf "  # %s\n" "$url"
    printf "  '%s': sha512:%s\n" "$ver" "$sum"
}

for v in "${@:-39.0.0}"; do
    dl_ver "$v"
done
