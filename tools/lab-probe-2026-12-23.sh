#!/usr/bin/env bash
# lab-probe-2026-12-23.sh
# Mide la maquina de Actions con el instrumento oficial del conectoma
# (tools/probe_maquina.py, rama titan/twohop-nulls, git blob
# b58a2bc76caae52541a111f287ea7150e2952e3e) y commitea el resultado.
# Solo lectura sobre la maquina; escribe un unico archivo de evidencia
# en la rama donde corre.
set -u
repo_nombre="${GITHUB_REPOSITORY##*/}"
dir_out="docs/evidencia/2026-12-23-probe-entorno"
out="${dir_out}/probe-actions-${repo_nombre}.txt"
url="https://raw.githubusercontent.com/gatehot59-star/drosophila-fep-connectome/titan/twohop-nulls/tools/probe_maquina.py"
esperado="b58a2bc76caae52541a111f287ea7150e2952e3e"
mkdir -p "${dir_out}"
{
  echo "# probe de entorno en GitHub Actions, escrito por el propio runner"
  echo "fecha_utc: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "repo: ${GITHUB_REPOSITORY:-?}"
  echo "repo_privado: ${PROBE_REPO_PRIVADO:-?}"
  echo "run_id: ${GITHUB_RUN_ID:-?}  run_attempt: ${GITHUB_RUN_ATTEMPT:-?}"
  echo "commit: ${GITHUB_SHA:-?}"
  echo "evento: ${GITHUB_EVENT_NAME:-?}"
  echo "instrumento_url: ${url}"
} > "${out}"
if curl --fail --silent --show-error --location --retry 3 --output /tmp/probe_maquina.py "${url}" 2>> "${out}"; then
  echo "instrumento_git_blob_sha: $(git hash-object /tmp/probe_maquina.py)" >> "${out}"
  echo "instrumento_git_blob_sha_esperado: ${esperado}" >> "${out}"
  echo "instrumento_sha256: $(sha256sum /tmp/probe_maquina.py | cut -d' ' -f1)" >> "${out}"
  python3 /tmp/probe_maquina.py >> "${out}" 2>&1
  echo "exit_probe: $?" >> "${out}"
else
  echo "FALLO la descarga del instrumento" >> "${out}"
fi
git config user.name "probe-entorno (runner de Actions)"
git config user.email "probe-entorno@users.noreply.github.com"
git add "${dir_out}"
git commit -m "medicion: probe de entorno escrito por el runner (${repo_nombre})" || exit 0
git push origin "HEAD:${GITHUB_REF_NAME}"
