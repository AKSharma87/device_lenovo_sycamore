#!/usr/bin/env bash
set -euo pipefail

DEVICE="sycamore"
VENDOR="lenovo"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
DEVICE_DIR="${ROOT_DIR}/device/${VENDOR}/${DEVICE}"
VENDOR_DIR="${ROOT_DIR}/vendor/${VENDOR}/${DEVICE}"
PROP_FILE="${VENDOR_DIR}/proprietary-files.txt"
OUT_PROP_DIR="${VENDOR_DIR}/proprietary"

SRC_DIR="${1:-${ROOT_DIR}/rooted_vendor_dump}"

if [[ ! -f "${PROP_FILE}" ]]; then
    echo "Error: ${PROP_FILE} not found." >&2
    exit 1
fi

if [[ ! -d "${SRC_DIR}" ]]; then
    echo "Error: Source dump directory '${SRC_DIR}' not found." >&2
    echo "Usage: $0 /path/to/rooted_vendor_dump" >&2
    exit 1
fi

rm -rf "${OUT_PROP_DIR}"
mkdir -p "${OUT_PROP_DIR}"

declare -a COPIED_FILES=()

while IFS= read -r raw_line || [[ -n "${raw_line}" ]]; do
    # Strip comments and leading/trailing whitespace
    line="${raw_line%%#*}"
    line="$(echo "${line}" | xargs || true)"
    [[ -z "${line}" ]] && continue

    optional=0
    if [[ "${line}" == -* ]]; then
        optional=1
        line="${line#-}"
    fi

    # Normalize relative path to vendor/<path>
    if [[ "${line}" == vendor/* ]]; then
        rel_path="${line}"
    else
        rel_path="vendor/${line}"
    fi

    src_file="${SRC_DIR}/${rel_path}"
    dst_file="${OUT_PROP_DIR}/${rel_path}"

    if [[ -f "${src_file}" ]]; then
        mkdir -p "$(dirname "${dst_file}")"
        cp -p "${src_file}" "${dst_file}"
        COPIED_FILES+=("${rel_path}")
    else
        if [[ "${optional}" -eq 1 ]]; then
            echo "Optional blob missing (skipped): ${rel_path}"
        else
            echo "Warning: Required blob not found: ${src_file}" >&2
        fi
    fi
done < "${PROP_FILE}"

cat << 'EOF' > "${VENDOR_DIR}/sycamore-vendor.mk"
# Automatically generated file. DO NOT MODIFY
#
# Lenovo TB336ZU (sycamore / MT6835) vendor product makefile

PRODUCT_SOONG_NAMESPACES += \
    vendor/lenovo/sycamore

PRODUCT_COPY_FILES += \
EOF

total="${#COPIED_FILES[@]}"
idx=0
for file_path in "${COPIED_FILES[@]}"; do
    idx=$((idx + 1))
    dst_path="vendor/lenovo/sycamore/proprietary/${file_path}"
    if [[ "${idx}" -lt "${total}" ]]; then
        echo "    ${dst_path}:$(echo "${file_path}" | sed 's|^vendor/||') \\" >> "${VENDOR_DIR}/sycamore-vendor.mk"
    else
        echo "    ${dst_path}:$(echo "${file_path}" | sed 's|^vendor/||')" >> "${VENDOR_DIR}/sycamore-vendor.mk"
    fi
done

echo "Extracted ${total} proprietary files to ${OUT_PROP_DIR}"
echo "Generated ${VENDOR_DIR}/sycamore-vendor.mk"
