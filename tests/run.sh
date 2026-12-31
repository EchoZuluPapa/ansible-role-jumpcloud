#!/usr/bin/env bash
# Run the role's tests in podman containers with systemd.
#
#   tests/run.sh                       all platforms
#   tests/run.sh rockylinux9 ubuntu2204   only these
#   KEEP=1 tests/run.sh                leave the containers running afterwards
#   LIVE=1 JUMPCLOUD_CONNECT_KEY=... tests/run.sh rockylinux9
#       also do a real install; registers the container in JumpCloud
#       (delete the system there afterwards)
#
# Per platform: agent already installed (the state every run after the first
# sees): apply, verify, then rerun and require no changes (apart from Ubuntu's
# apt cache refresh, which always changes). A fresh install needs a real
# connect key (the Kickstart download is made even in check mode), so it only
# runs with LIVE=1.
set -euo pipefail
cd "$(dirname "$0")/.."

all=(rockylinux9 rockylinux8 ubuntu2204)
if [ $# -gt 0 ]; then platforms=("$@"); else platforms=("${all[@]}"); fi

image() { echo "docker.io/geerlingguy/docker-$1-ansible:latest"; }
start() {
  podman rm -f -t 0 "jc-test-$1" >/dev/null 2>&1 || true
  podman run -d --name "jc-test-$1" --systemd=always "$(image "$1")" >/dev/null
  for _ in $(seq 1 30); do
    state=$(podman exec "jc-test-$1" systemctl is-system-running 2>/dev/null || true)
    case "$state" in running | degraded) break ;; esac
    sleep 1
  done
  case "$state" in running | degraded) ;; *)
    echo "jc-test-$1: systemd did not start" >&2
    return 1
    ;;
  esac
  # EL 8's platform Python (3.6) is too old for current ansible-core.
  if [ "$1" = rockylinux8 ]; then
    podman exec "jc-test-$1" dnf -q -y install python3.11 >/dev/null
  fi
}
cleanup() {
  [ "${KEEP:-0}" = 1 ] && return 0
  for p in "${platforms[@]}"; do podman rm -f -t 0 "jc-test-$p" >/dev/null 2>&1 || true; done
}
trap cleanup EXIT

play() { ansible-playbook -i tests/inventory tests/test.yml "$@"; }

for p in "${platforms[@]}"; do
  host="jc-test-$p"
  echo "=== $p: agent already installed"
  start "$p"
  play --limit "$host" -e scenario=installed

  echo "=== $p: agent already installed, second run must not change anything"
  out=$(play --limit "$host" -e scenario=installed 2>&1) || { echo "$out"; exit 1; }
  changed=$(awk '/^TASK \[/{task=$0} /^changed:/{print task}' <<<"$out" | grep -v 'Update apt-cache' || true)
  if [ -n "$changed" ]; then
    echo "$out"
    echo "Not idempotent, changed on the second run:" >&2
    echo "$changed" >&2
    exit 1
  fi
  echo "ok: no changes"

  if [ "${LIVE:-0}" = 1 ]; then
    echo "=== $p: LIVE fresh install (registers this container in JumpCloud)"
    start "$p"
    play --limit "$host" -e scenario=live
  fi
done
echo "All tests passed: ${platforms[*]}"
