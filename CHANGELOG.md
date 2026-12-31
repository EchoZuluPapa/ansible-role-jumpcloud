Ansible Role - JumpCloud: Changelog
=====================================
A list of all the changes made to this repo and the role it contains

Version 1.3.1
-------------

1. Don't fail on EL 9 systems with `curl-minimal`: only install curl when the `curl` command is missing (installing
   the full `curl` package conflicts with `curl-minimal`)
2. Tests: podman containers (Rocky Linux 9 and 8, Ubuntu 22.04) replace Test Kitchen; CI runs them on every pull
   request

Version 1.3.0
-------------

1. Moved to EchoZuluPapa/ansible-role-jumpcloud (the original repo is archived); history kept
2. Added Rocky Linux (EL 9) support
3. Skip the jcagent service check in check mode
4. ansible-lint (production profile) clean; CI runs it on every push and pull request
5. Releases are tagged `vX.Y.Z` automatically from pull request labels

Version 1.2.0
-------------

1. Added Ubuntu 22.04 support
2. Removed Ubuntu 16.04 support
3. Kitchen will now use AWS for testing (A change forced by VirtualBox not supporting Apple Silicon)

Version 1.1.2
-------------

1. Adding missing `test-kitchen` gem to Gemfile

Version 1.1.1
-------------

1. Adding Ubuntu 20.04 to metadata file.

Version 1.1.0
-------------

1. Added testing and support for Ubuntu 20.04

Version 1.0.0
-------------

1. Initial Release of repository

Role Changes:

1. Initial release

Return to [README](README.md)
