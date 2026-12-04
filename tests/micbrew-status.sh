#!/bin/bash
set -euo pipefail

project_dir="$(cd -- "$(dirname -- "$0")/.." && pwd)"
source "$project_dir/lib/bottle.sh"

tmp_dir="$(mktemp -d "${TMPDIR:-/tmp}/micbrew-status-test.XXXXXX")"
trap 'rm -rf -- "$tmp_dir"' EXIT

cat >"$tmp_dir/api.json" <<'EOF'
[
  {
    "name": "aom",
    "versions": {"stable": "3.11.0"},
    "revision": 0,
    "version_scheme": 0,
    "urls": {"stable": {"url": "https://example.invalid/aom-3.11.0.tar.gz"}},
    "bottle": {"stable": {"files": {"arm64_sequoia": {}}}}
  },
  {
    "name": "llvm",
    "versions": {"stable": "23.1.6"},
    "revision": 0,
    "version_scheme": 0,
    "urls": {"stable": {"url": "https://example.invalid/llvm-23.1.6.tar.gz"}}
  },
  {
    "name": "ffmpeg",
    "versions": {"stable": "7.1.1"},
    "revision": 1,
    "version_scheme": 0,
    "urls": {"stable": {"url": "https://example.invalid/ffmpeg-7.1.1.tar.gz"}}
  },
  {
    "name": "mplayer",
    "versions": {"stable": "1.5"},
    "revision": 4,
    "version_scheme": 0,
    "urls": {"stable": {"url": "https://example.invalid/mplayer-1.5.tar.gz"}}
  },
  {
    "name": "docker",
    "versions": {"stable": "28.0.1"},
    "revision": 0,
    "version_scheme": 0,
    "urls": {"stable": {"url": "https://example.invalid/docker-28.0.1.tar.gz"}}
  },
  {
    "name": "docker-compose",
    "versions": {"stable": "2.33.0"},
    "revision": 0,
    "version_scheme": 0,
    "urls": {"stable": {"url": "https://example.invalid/docker-compose-2.33.0.tar.gz"}}
  },
  {
    "name": "pandoc",
    "versions": {"stable": "3.6.1"},
    "revision": 0,
    "version_scheme": 0,
    "urls": {"stable": {"url": "https://example.invalid/pandoc-3.6.1.tar.gz"}},
    "variations": {
      "tahoe": {
        "revision": 1
      }
    }
  },
  {
    "name": "wget",
    "versions": {"stable": "1.25.0"},
    "revision": 0,
    "version_scheme": 0,
    "urls": {"stable": {"url": "https://example.invalid/wget-1.25.0-new.tar.gz"}}
  }
]
EOF

cat >"$tmp_dir/formulae.json" <<'EOF'
["aom", "llvm", "ffmpeg", "mplayer", "docker", "docker-compose", "pandoc", "wget", "removed-formula"]
EOF

aom_seq="$(bottle_identity aom "$(jq -c '{formulae: [.[] | select(.name == "aom")]}' "$tmp_dir/api.json")" sequoia | cut -f2)"
pandoc_tahoe="$(bottle_identity pandoc "$(jq -c '{formulae: [.[] | select(.name == "pandoc") | .revision = 1]}' "$tmp_dir/api.json")" tahoe | cut -f2)"

# Create mock artifacts:
# - aom: exact sequoia match (available)
# - llvm: older live sequoia bottle 23.1.5 (building in active run -> 23.1.5 -> 23.1.6)
# - docker-compose: older live sequoia bottle 2.32.0 (outdated; must NOT match 'docker'!)
# - docker: only an expired bottle (so docker is 'unbuilt', NOT 'outdated'!)
# - wget: same version 1.25.0, different digest (outdated, source changed)
# - pandoc: foreign repo artifact for sequoia (ignored -> unbuilt on sequoia), valid tahoe artifact (available on tahoe)
cat >"$tmp_dir/artifacts.json" <<EOF
[
  {
    "artifacts": [
      {
        "name": "$aom_seq",
        "expired": false,
        "created_at": "2026-12-01T10:00:00Z",
        "expires_at": "2027-03-01T10:00:00Z",
        "workflow_run": {"id": 100, "head_repository_id": 1, "repository_id": 1}
      },
      {
        "name": "llvm-23.1.5-aaaaaaaaaaaa-sequoia-intel-bottle",
        "expired": false,
        "created_at": "2026-11-20T10:00:00Z",
        "expires_at": "2027-02-20T10:00:00Z",
        "workflow_run": {"id": 90, "head_repository_id": 1, "repository_id": 1}
      },
      {
        "name": "docker-compose-2.32.0-bbbbbbbbbbbb-sequoia-intel-bottle",
        "expired": false,
        "created_at": "2026-11-25T10:00:00Z",
        "expires_at": "2027-02-25T10:00:00Z",
        "workflow_run": {"id": 95, "head_repository_id": 1, "repository_id": 1}
      },
      {
        "name": "docker-28.0.0-cccccccccccc-sequoia-intel-bottle",
        "expired": true,
        "created_at": "2026-09-01T10:00:00Z",
        "expires_at": "2026-11-30T10:00:00Z",
        "workflow_run": {"id": 50, "head_repository_id": 1, "repository_id": 1}
      },
      {
        "name": "wget-1.25.0-dddddddddddd-sequoia-intel-bottle",
        "expired": false,
        "created_at": "2026-11-28T10:00:00Z",
        "expires_at": "2027-02-28T10:00:00Z",
        "workflow_run": {"id": 98, "head_repository_id": 1, "repository_id": 1}
      },
      {
        "name": "pandoc-3.6.1-eeeeeeeeeeee-sequoia-intel-bottle",
        "expired": false,
        "created_at": "2026-12-01T10:00:00Z",
        "expires_at": "2027-03-01T10:00:00Z",
        "workflow_run": {"id": 99, "head_repository_id": 999, "repository_id": 1}
      },
      {
        "name": "$pandoc_tahoe",
        "expired": false,
        "created_at": "2026-12-02T10:00:00Z",
        "expires_at": "2027-03-02T10:00:00Z",
        "workflow_run": {"id": 200, "head_repository_id": 1, "repository_id": 1}
      }
    ]
  }
]
EOF

# Create a mock `gh` CLI in tmp_dir.
cat >"$tmp_dir/gh" <<'MOCK'
#!/bin/bash
set -euo pipefail
args="$*"
if [[ "$args" == *"actions/artifacts"* ]]; then
  cat "$MICBREW_TEST_DIR/artifacts.json"
elif [[ "$args" == *"workflows/bottle.yml/runs"* ]]; then
  cat <<'JSON'
{
  "workflow_runs": [
    {
      "id": 142,
      "run_number": 142,
      "status": "in_progress",
      "display_title": "Build an Intel Homebrew bottle for Sequoia (configured list)",
      "created_at": "2026-12-03T07:00:00Z"
    },
    {
      "id": 141,
      "run_number": 141,
      "status": "completed",
      "conclusion": "failure",
      "display_title": "Build an Intel Homebrew bottle for Sequoia (configured list)",
      "updated_at": "2026-12-02T22:00:00Z"
    }
  ]
}
JSON
elif [[ "$args" == *"workflows/bottle-tahoe.yml/runs"* ]]; then
  cat <<'JSON'
{
  "workflow_runs": [
    {
      "id": 200,
      "run_number": 20,
      "status": "completed",
      "conclusion": "success",
      "display_title": "Build an Intel Homebrew bottle for Tahoe (configured list)",
      "updated_at": "2026-12-02T11:00:00Z"
    }
  ]
}
JSON
elif [[ "$args" == *"actions/runs/142/jobs"* ]]; then
  cat <<'JSON'
[
  {
    "jobs": [
      {
        "name": "select-formulae",
        "status": "completed",
        "conclusion": "success"
      },
      {
        "name": "wave-0 (llvm)",
        "status": "in_progress",
        "conclusion": null,
        "started_at": "2026-12-03T07:05:00Z",
        "steps": [
          {"name": "Checkout", "status": "completed", "conclusion": "success"},
          {"name": "Build bottle", "status": "in_progress", "conclusion": null}
        ]
      },
      {
        "name": "wave-0 (ffmpeg)",
        "status": "queued",
        "conclusion": null
      },
      {
        "name": "wave-1",
        "status": "waiting",
        "conclusion": null
      }
    ]
  }
]
JSON
elif [[ "$args" == *"actions/runs/141/jobs"* ]]; then
  cat <<'JSON'
[
  {
    "jobs": [
      {
        "name": "wave-0 (mplayer)",
        "status": "completed",
        "conclusion": "failure",
        "started_at": "2026-12-02T21:00:00Z",
        "completed_at": "2026-12-02T21:15:00Z",
        "steps": [
          {"name": "Build bottle", "status": "completed", "conclusion": "failure"}
        ]
      }
    ]
  }
]
JSON
elif [[ "$args" == *"actions/runs/200/jobs"* ]]; then
  echo '[{"jobs": []}]'
else
  echo "Unexpected gh invocation: $args" >&2
  exit 1
fi
MOCK
chmod +x "$tmp_dir/gh"

export MICBREW_TEST_DIR="$tmp_dir"
export PATH="$tmp_dir:$PATH"

# 1. JSON output verification for Sequoia.
json_out="$("$project_dir/bin/micbrew-status" \
  --os sequoia \
  --formulae-file "$tmp_dir/formulae.json" \
  --api-file "$tmp_dir/api.json" \
  --json)"

jq -e '
  .os == "sequoia"
  and .workflow == "bottle.yml"
  and .counts.total == 9
  and .counts.available == 1
  and .counts.behind == 7
  and .counts.building == 1
  and .counts.queued == 1
  and .counts.failed == 1
  and .counts.outdated == 2
  and .counts.unbuilt == 2
  and .counts.unknown == 1
  and .runs.has_unexpanded_waves == true
  and (.packages[] | select(.name == "aom") | .status == "available" and .homebrew_version == "3.11.0")
  and (.packages[] | select(.name == "llvm") | .status == "building" and .micbrew_version == "23.1.5" and .homebrew_version == "23.1.6" and .job.wave == "wave-0" and .job.step == "Build bottle")
  and (.packages[] | select(.name == "ffmpeg") | .status == "queued" and .micbrew_version == null and .homebrew_version == "7.1.1_1" and .job.wave == "wave-0")
  and (.packages[] | select(.name == "mplayer") | .status == "failed" and .job.run_number == 141 and .job.step == "Build bottle")
  and (.packages[] | select(.name == "docker-compose") | .status == "outdated" and .micbrew_version == "2.32.0" and .homebrew_version == "2.33.0")
  and (.packages[] | select(.name == "docker") | .status == "unbuilt" and .micbrew_version == null)
  and (.packages[] | select(.name == "wget") | .status == "outdated" and .micbrew_version == "1.25.0" and .homebrew_version == "1.25.0")
  and (.packages[] | select(.name == "pandoc") | .status == "unbuilt" and .micbrew_version == null)
  and (.packages[] | select(.name == "removed-formula") | .status == "unknown")
' <<<"$json_out" >/dev/null

# 2. Human-readable output, --behind, and --available filters.
full_out="$("$project_dir/bin/micbrew-status" \
  --os sequoia \
  --formulae-file "$tmp_dir/formulae.json" \
  --api-file "$tmp_dir/api.json" \
  --no-color)"
grep -Fq "Active run: #142 (in_progress, later waves pending)" <<<"$full_out"
grep -Fq "In current run (2)" <<<"$full_out"
grep -Fq "23.1.5 → 23.1.6" <<<"$full_out"
grep -Fq "1.25.0 (source changed)" <<<"$full_out"
grep -Fq "Available — up to date with Homebrew (1)" <<<"$full_out"

behind_out="$("$project_dir/bin/micbrew-status" \
  --os sequoia \
  --formulae-file "$tmp_dir/formulae.json" \
  --api-file "$tmp_dir/api.json" \
  --behind --no-color)"
! grep -Fq "Available — up to date with Homebrew" <<<"$behind_out"
grep -Fq "Outdated — older bottle available (2)" <<<"$behind_out"

avail_out="$("$project_dir/bin/micbrew-status" \
  --os sequoia \
  --formulae-file "$tmp_dir/formulae.json" \
  --api-file "$tmp_dir/api.json" \
  --available --no-color)"
grep -Fq "Available — up to date with Homebrew (1)" <<<"$avail_out"
! grep -Fq "In current run" <<<"$avail_out"

# 3. Tahoe OS variation + workflow selection.
tahoe_out="$("$project_dir/bin/micbrew-status" \
  --os tahoe \
  --formulae-file "$tmp_dir/formulae.json" \
  --api-file "$tmp_dir/api.json" \
  --json)"
jq -e '
  .os == "tahoe"
  and .workflow == "bottle-tahoe.yml"
  and .counts.available == 1
  and (.packages[] | select(.name == "pandoc") | .status == "available" and .homebrew_version == "3.6.1_1")
' <<<"$tahoe_out" >/dev/null

echo "micbrew-status tests passed"
