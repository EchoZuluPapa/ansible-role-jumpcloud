Ansible Role - JumpCloud
==========================
Installs and connects the JumpCloud Agent on the Linux distributions JumpCloud supports.

Maintained by [EchoZuluPapa](https://github.com/EchoZuluPapa). Originally created by Route 1337 LLC
([route1337/ansible-role-jumpcloud](https://github.com/route1337/ansible-role-jumpcloud), now archived); the full
history is kept here.

What this role does
-------------------
1. Download and install the JumpCloud Agent
2. Configure the agent with your JumpCloud organization's "Connect Key"
3. Make sure the JumpCloud Agent is enabled and started

Supported
---------
The distributions on JumpCloud's
[supported Linux list](https://jumpcloud.com/support/agent-compatibility-system-requirements-and-impacts), each tested
in CI:

| Distribution | Versions |
|---|---|
| Amazon Linux | 2023 |
| Debian | 12, 13 |
| Fedora | 43, 44 |
| Oracle Linux | 9 |
| Red Hat Enterprise Linux | 9, 10 |
| Rocky Linux | 8, 9 |
| Ubuntu | 22.04, 24.04, 26.04 |

Ubuntu 18.04 and 20.04 are supported too but untested: their Python (3.6, 3.8) is too old for current ansible-core,
so they need ansible-core 2.16 or older (18.04) or 2.18 or older (20.04). Linux Mint 21/22 and Pop!_OS 22.04 are
supported but untested as well (no container images). CentOS still runs the role
for existing users, although JumpCloud no longer supports it. On any other distribution the role does nothing.
EL 8 needs a newer Python for current ansible-core, e.g. `python3.11`.

Variables
---------
The following variables are required:

1. `jumpcloud.connect_key` - The JumpCloud organization's "Connect Key" for downloading and binding the agent to the org.

Credentials Note
----------------
The JumpCloud Connect Key cannot be changed so protect it very carefully when including it in test data or
inventories.

Installation
------------
```yaml
# roles/requirements.yml
roles:
  - name: jumpcloud
    src: https://github.com/EchoZuluPapa/ansible-role-jumpcloud.git
    scm: git
    version: v1.3.0
```

```sh
ansible-galaxy role install -r roles/requirements.yml
```

Releases
--------
Releases are tagged `vX.Y.Z` and published under [Releases](../../releases). A pull request that changes the role
(`defaults/`, `files/`, `handlers/`, `meta/`, `tasks/`, `templates/`, `vars/`) needs exactly one of the labels `major`,
`minor` or `patch` and a description; when it merges, the version is bumped accordingly, the merge commit is tagged
and a GitHub Release is published with the description as notes. Pull requests that only touch docs, tests or CI need
no label.

Testing
-------
CI runs `ansible-lint` (production profile) and the podman tests (every platform in the table above) on every push and
pull request. See [TESTING.md](TESTING.md) to run them locally, including an optional live install with a real connect
key.

License
-------
MIT, see [LICENSE](LICENSE). Copyright 2020 Route 1337 LLC.
