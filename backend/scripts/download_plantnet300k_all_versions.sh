#!/usr/bin/env bash
# Download every published version of Pl@ntNet-300K from Zenodo.
# Concept DOI: 10.5281/zenodo.4726652
# Source record (v1.0): https://zenodo.org/records/4726653
#
# Usage:
#   ./backend/scripts/download_plantnet300k_all_versions.sh
#   DEST=/Volumes/BigDisk/plantnet300k ./backend/scripts/download_plantnet300k_all_versions.sh
#   SKIP_LARGE=1 ./backend/scripts/download_plantnet300k_all_versions.sh   # metadata only
#
set -euo pipefail

ROOT_RECORD_ID="${ROOT_RECORD_ID:-4726653}"
DEST="${DEST:-}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
if [[ -z "${DEST}" ]]; then
  DEST="${REPO_ROOT}/backend/data/raw/plantnet300k"
fi
SKIP_LARGE="${SKIP_LARGE:-0}"
LARGE_THRESHOLD_BYTES="${LARGE_THRESHOLD_BYTES:-100000000}" # 100 MB

mkdir -p "${DEST}"
cd "${DEST}"

echo "Destination: ${DEST}"
df -h "${DEST}" | tail -1

need_bytes=0
versions_json="$(mktemp)"
trap 'rm -f "${versions_json}"' EXIT

curl -fsSL "https://zenodo.org/api/records/${ROOT_RECORD_ID}/versions" -o "${versions_json}"

python3 - "${versions_json}" <<'PY'
import json, sys
from pathlib import Path
data = json.loads(Path(sys.argv[1]).read_text())
hits = data["hits"]["hits"]
print(f"Found {data['hits']['total']} version(s)")
total = 0
for h in hits:
    size = sum(f.get("size", 0) for f in h.get("files", []))
    total += size
    print(f"  v{h['metadata'].get('version')}  record={h['id']}  {size/1e9:.2f} GB")
print(f"Total payload: {total/1e9:.2f} GB")
Path("/tmp/plantnet300k_need_bytes").write_text(str(total))
PY

need_bytes="$(cat /tmp/plantnet300k_need_bytes)"
avail_kb="$(df -k "${DEST}" | awk 'NR==2{print $4}')"
avail_bytes=$((avail_kb * 1024))
# Keep ~5 GB headroom
required=$((need_bytes + 5 * 1000 * 1000 * 1000))
if [[ "${SKIP_LARGE}" != "1" && "${avail_bytes}" -lt "${required}" ]]; then
  echo ""
  echo "ERROR: not enough free disk space."
  echo "  Need about $((required / 1000000000)) GB (dataset + 5 GB headroom)"
  echo "  Available: $((avail_bytes / 1000000000)) GB at ${DEST}"
  echo ""
  echo "Free space, attach a larger volume, then re-run with:"
  echo "  DEST=/path/to/big/disk/plantnet300k $0"
  echo ""
  echo "Or download metadata/small files only:"
  echo "  SKIP_LARGE=1 $0"
  exit 1
fi

download_one() {
  local url="$1"
  local out="$2"
  local expected_md5="$3"
  local size="$4"

  mkdir -p "$(dirname "${out}")"
  if [[ -f "${out}" ]]; then
    local have
    have="$(stat -f%z "${out}" 2>/dev/null || stat -c%s "${out}")"
    if [[ "${have}" == "${size}" ]]; then
      if [[ -n "${expected_md5}" ]]; then
        local got
        got="$(md5 -q "${out}" 2>/dev/null || md5sum "${out}" | awk '{print $1}')"
        if [[ "${got}" == "${expected_md5}" ]]; then
          echo "  OK (exists, checksum match): ${out}"
          return 0
        fi
        echo "  WARN size matches but md5 mismatch; re-downloading ${out}"
      else
        echo "  OK (exists, size match): ${out}"
        return 0
      fi
    fi
  fi

  echo "  Downloading ${out} ($(( size / 1000000 )) MB) ..."
  # Resume-capable; follow redirects; fail on HTTP errors
  curl -fL --retry 5 --retry-delay 5 -C - --progress-bar \
    -o "${out}.partial" "${url}"
  mv "${out}.partial" "${out}"

  if [[ -n "${expected_md5}" ]]; then
    local got
    got="$(md5 -q "${out}" 2>/dev/null || md5sum "${out}" | awk '{print $1}')"
    if [[ "${got}" != "${expected_md5}" ]]; then
      echo "  ERROR md5 mismatch for ${out}: expected ${expected_md5}, got ${got}"
      exit 1
    fi
    echo "  OK checksum ${expected_md5}"
  fi
}

python3 - "${versions_json}" <<'PY' > /tmp/plantnet300k_manifest.tsv
import json, sys
from pathlib import Path
data = json.loads(Path(sys.argv[1]).read_text())
for h in data["hits"]["hits"]:
    ver = h["metadata"].get("version") or str(h["id"])
    rid = h["id"]
    for f in h.get("files", []):
        key = f["key"]
        size = f["size"]
        md5 = (f.get("checksum") or "").replace("md5:", "")
        url = f["links"]["self"]
        # path: v{ver}/filename
        safe_ver = ver.replace("/", "_")
        out = f"v{safe_ver}/{key}"
        print(f"{rid}\t{ver}\t{out}\t{size}\t{md5}\t{url}")
PY

echo ""
echo "Starting downloads..."
while IFS=$'\t' read -r rid ver out size md5 url; do
  if [[ "${SKIP_LARGE}" == "1" && "${size}" -ge "${LARGE_THRESHOLD_BYTES}" ]]; then
    echo "  SKIP large file (SKIP_LARGE=1): ${out} ($(( size / 1000000000 )) GB)"
    continue
  fi
  echo "[record ${rid} / v${ver}] ${out}"
  download_one "${url}" "${out}" "${md5}" "${size}"
done < /tmp/plantnet300k_manifest.tsv

echo ""
echo "Done. Files under: ${DEST}"
find "${DEST}" -type f | sort
