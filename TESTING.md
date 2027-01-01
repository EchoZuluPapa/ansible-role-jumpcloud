Ansible Role - JumpCloud: Testing
===================================
The role is tested in podman containers with systemd, on every distribution and version on JumpCloud's supported Linux
list that has a container image: Amazon Linux 2023, Debian 12 and 13, Fedora 43 and 44, Oracle Linux 9, RHEL 9 and 10
(UBI), Rocky Linux 8 and 9, Ubuntu 22.04, 24.04 and 26.04. Linux Mint and Pop!_OS have no images, and Ubuntu 18.04 and
20.04 have a Python too old for current ansible-core; they are untested. CI runs the same tests on every push and pull
request.

What is tested
--------------
**Agent already installed** (default, no JumpCloud account needed): this is what every run after the first sees.
The test creates `/opt/jc` and a stand-in `jcagent` service, applies the role, and checks that

- the role ran (it skips unsupported distributions silently),
- the Kickstart download and the install are skipped,
- the `curl` command is available (installed only if missing; EL 9 provides it through `curl-minimal`),
- `jcagent` is enabled and running and no install script is left in `/tmp`,
- a second run changes nothing (apart from Ubuntu's apt cache refresh, which always reports a change).

**Live fresh install** (opt-in): a real install with your connect key. JumpCloud's Kickstart download needs a valid
key (it answers 401 otherwise, even in check mode), so a fresh install can't be tested without one. **It registers
each test container as a system in your JumpCloud organisation**; delete them there afterwards.

Requirements
------------
- podman
- `pip install -r tests/requirements.txt` (ansible-core)
- `ansible-galaxy collection install -r tests/requirements.yml` (containers.podman)

Rocky Linux 8's platform Python is 3.6, which current ansible-core can't use on targets; the test installs
`python3.11` there, as a real EL 8 host managed with current Ansible needs too.

Running the tests
-----------------
```sh
tests/run.sh                          # all platforms
tests/run.sh rockylinux9 ubuntu2204   # only these
KEEP=1 tests/run.sh rockylinux9       # leave the container running to inspect it

# Live install (registers the container in JumpCloud!). Never commit the key.
LIVE=1 JUMPCLOUD_CONNECT_KEY="$(cat /path/to/connect-key)" tests/run.sh rockylinux9
```

The containers are named `jc-test-<platform>` and are removed when the run ends (unless `KEEP=1`).
