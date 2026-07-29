#!/usr/bin/env bash

# Copyright (c) 2026 Chanho Park
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
readonly SCRIPT_DIR
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd -P)"
readonly REPO_ROOT
readonly WORKSPACE="${REPO_ROOT}/workspace"
readonly BUILD_DIR="${REPO_ROOT}/build"
readonly APOLLO_WORKSPACE="${WORKSPACE}/apollo-saturn"
readonly VENV="${APOLLO_WORKSPACE}/.venv"
readonly PM_WORKSPACE="${APOLLO_WORKSPACE}/pm-workspace"
readonly RESOURCES="${APOLLO_WORKSPACE}/visual-system-designer-resources"
readonly RESOURCES_URL="https://github.com/antmicro/visual-system-designer-resources.git"
readonly RESOURCES_COMMIT="4a94c8af0fb8b0426b3465f5eeffc44e8142769e"
readonly REQUIREMENTS="${REPO_ROOT}/demo/apollo-saturn/requirements.txt"
readonly SPECIFICATION="${REPO_ROOT}/demo/apollo-saturn/components-specification.json"
readonly DATAFLOW="${REPO_ROOT}/demo/apollo-saturn/saturn-board-overview.json"

fail() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

for command in git node npm python3; do
    command -v "${command}" >/dev/null || fail "${command} is required"
done

[[ "$(node -p 'process.versions.node.split(".")[0]')" == "20" ]] ||
    fail "Node.js 20 is required; run 'nvm install && nvm use'"

python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))' ||
    fail "Python 3.9 or newer is required"

mkdir -p "${APOLLO_WORKSPACE}"

if [[ ! -x "${VENV}/bin/python" ]]; then
    python3 -m venv "${VENV}"
fi

"${VENV}/bin/python" -m pip install \
    --disable-pip-version-check \
    --requirement "${REQUIREMENTS}"

if [[ ! -e "${RESOURCES}" ]]; then
    git clone --filter=blob:none "${RESOURCES_URL}" "${RESOURCES}"
elif [[ ! -d "${RESOURCES}/.git" ]]; then
    fail "${RESOURCES} exists but is not a Git repository"
fi

[[ -z "$(git -C "${RESOURCES}" status --porcelain)" ]] ||
    fail "${RESOURCES} has local changes"

if ! git -C "${RESOURCES}" cat-file -e "${RESOURCES_COMMIT}^{commit}" 2>/dev/null; then
    git -C "${RESOURCES}" fetch --depth=1 origin "${RESOURCES_COMMIT}"
fi

if [[ "$(git -C "${RESOURCES}" rev-parse HEAD)" != "${RESOURCES_COMMIT}" ]]; then
    git -C "${RESOURCES}" checkout --detach "${RESOURCES_COMMIT}"
fi

validate_options=()
if [[ -d "${PM_WORKSPACE}/frontend/node_modules" ]]; then
    validate_options+=(--skip-install-deps)
fi

"${VENV}/bin/pipeline_manager" validate \
    --workspace-directory "${PM_WORKSPACE}" \
    "${validate_options[@]}" \
    "${SPECIFICATION}" \
    "${DATAFLOW}"

"${VENV}/bin/pipeline_manager" build static-html \
    "${SPECIFICATION}" \
    "${DATAFLOW}" \
    --output-directory "${BUILD_DIR}" \
    --workspace-directory "${PM_WORKSPACE}" \
    --assets-directory "${RESOURCES}/assets" \
    --editor-title "Saturn Board - Apollo SoC ADAS" \
    --skip-install-deps \
    --skip-frontend-copying

printf '\nBuilt Apollo Saturn demo in %s\n' "${BUILD_DIR}"
printf 'Serve it with:\n'
printf '  python3 -m http.server 8000 --bind 0.0.0.0 --directory %q\n' \
    "${BUILD_DIR}"
