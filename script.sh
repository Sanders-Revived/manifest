#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Uso: $0 {sanders|deen} [caminho/.repo/local_manifests]" >&2
}

device=${1:-}
case "$device" in
    sanders|deen) ;;
    *) usage; exit 2 ;;
esac

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
manifest_dir=${2:-$script_dir}

if [[ ! -d "$manifest_dir" ]]; then
    echo "Diretório de manifests não existe: $manifest_dir" >&2
    exit 1
fi

template="$script_dir/devices/$device.xml.in"
if [[ ! -f "$template" ]]; then
    echo "Manifest do dispositivo não encontrado: $template" >&2
    exit 1
fi

cp "$template" "$manifest_dir/device.xml"

# Keep source patches untouched and materialize only the patches for the
# selected device. Deen shares the NFC changes but not the Sanders-specific
# build and recovery patches.
active_patches="$manifest_dir/enabled-patches"
rm -rf -- "$active_patches"
mkdir -p "$active_patches"
while IFS= read -r -d '' patch_file; do
    relative_path=${patch_file#"$script_dir"/}
    if [[ "$device" == "deen" && "$relative_path" != packages/apps/Settings/*nfc* && "$relative_path" != packages/modules/Nfc/*nfc* ]]; then
        continue
    fi
    mkdir -p "$active_patches/$(dirname -- "$relative_path")"
    cp -- "$script_dir/$relative_path" "$active_patches/$relative_path"
done < <(find "$script_dir" -type f -name '*.patch' -not -path "$active_patches/*" -print0)

rom_root=$(pwd)
while IFS= read -r -d '' patch_file; do
    relative_path=${patch_file#"$active_patches"/}
    project_path=$(dirname -- "$relative_path")
    project_dir="$rom_root/$project_path"

    if [[ ! -d "$project_dir/.git" && ! -f "$project_dir/.git" ]]; then
        echo "Aguardando sync do projeto: $project_path"
        continue
    fi

    if git -C "$project_dir" apply --reverse --check "$patch_file" >/dev/null 2>&1; then
        echo "Já aplicado: $relative_path"
        continue
    fi

    echo "Aplicando: $relative_path"
    git -C "$project_dir" am "$patch_file"
done < <(find "$active_patches" -type f -name '*.patch' -print0 | sort -z)

echo "Manifest ativo: $device ($manifest_dir/device.xml)"
echo "Patches ativos: $active_patches"
echo "Patches ativos aplicados. Projetos comuns ficam em common.xml."
