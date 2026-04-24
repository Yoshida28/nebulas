#!/usr/bin/env bash
set -Eeuo pipefail

REPO_URL="${REPO_URL:-https://github.com/Yoshida28/nebulas.git}"
BRANCH="${BRANCH:-main}"
DEPLOY_PATH="${DEPLOY_PATH:-/var/www/nebulas}"
APP_NAME="${APP_NAME:-nebulas}"
HEALTHCHECK_URL="${HEALTHCHECK_URL:-http://127.0.0.1:3000/health}"
KEEP_RELEASES="${KEEP_RELEASES:-5}"

mkdir -p "${DEPLOY_PATH}/releases" "${DEPLOY_PATH}/shared"
timestamp="$(date +%Y%m%d%H%M%S)"
release_dir="${DEPLOY_PATH}/releases/${timestamp}"
current_link="${DEPLOY_PATH}/current"
previous_link="${DEPLOY_PATH}/previous"

rollback() {
  if [[ -L "${previous_link}" ]]; then
    ln -sfn "$(readlink -f "${previous_link}")" "${current_link}"
    sudo systemctl restart "${APP_NAME}" || true
  fi
}
trap 'rollback; exit 1' ERR

git clone --depth 1 --branch "${BRANCH}" "${REPO_URL}" "${release_dir}"
cd "${release_dir}"
npm install --omit=dev

if [[ -L "${current_link}" ]]; then
  ln -sfn "$(readlink -f "${current_link}")" "${previous_link}"
fi
ln -sfn "${release_dir}" "${current_link}"

sudo systemctl daemon-reload
sudo systemctl restart "${APP_NAME}"

for i in $(seq 1 20); do
  if curl -fsS "${HEALTHCHECK_URL}" >/dev/null; then
    break
  fi
  if [[ "${i}" -eq 20 ]]; then
    exit 1
  fi
  sleep 3
done

ls -1dt "${DEPLOY_PATH}"/releases/* 2>/dev/null | awk "NR>${KEEP_RELEASES}" | xargs -r rm -rf
