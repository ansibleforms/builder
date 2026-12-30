# AnsibleForms Execution Environment Builder

[![CI](https://img.shields.io/github/actions/workflow/status/ansibleforms/builder/ci.yml?branch=main&label=CI)](https://github.com/ansibleforms/builder/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-GPL--3.0-blue)](LICENSE)
[![Docs](https://img.shields.io/badge/docs-ansibleforms.com-informational)](https://ansibleforms.com)

The builder of the Execution Environment images an [AnsibleForms](https://github.com/ansibleforms/ansibleforms) controller defines, written in Go.
It joins the controller, builds each image the Designer asks for with BuildKit, and pushes it to its registry.

The [AnsibleForms Installer](https://github.com/ansibleforms/installer) sets it up: run it on a Linux server and choose the Builder role.

```bash
curl -fsSL https://ansibleforms.com/install | sh
```

## Features

The controller decides what to build; the builder builds it, and knows nothing else.

- **Joins like a Runner:** dials the controller, with a join token or an admin's approval
- **Builds with BuildKit:** a rootless buildkitd of its own, or the one `BUILDKIT_HOST` names
- **Several at once:** one build at a time, or as many as its page or `BUILDER_MAX_JOBS` allows
- **Pushes to any registry:** the login comes sealed with each build and is never kept
- **amd64, arm64 or both:** one multi-architecture image; the other one needs QEMU on the host
- **Signs and lists:** cosign signatures, offline, and an SBOM pushed with the image
- **Live log:** every line of a build reaches the controller's job, its secrets masked
- **Survives a drop:** what the controller did not store yet is sent again after a reconnect
- **Needs nothing more:** no database, no repositories, no playbooks
- **Image or binary:** its image, or a static binary for Linux on each release, run as a service

## How it works

The controller's Designer defines the execution environments; the builder builds each one as a job:

- **Defined in the Designer:** it writes each execution environment's Dockerfile
- **A build is a job:** handed to an online builder, its log and result coming back as the job's
- **Sealed secrets:** the registry login and the signing key come sealed for that builder only
- **Architectures:** `amd64`, `arm64` or `all`; the one that is not the host's is emulated with QEMU
- **Any release:** it works with every controller that speaks the same socket contract

## The AnsibleForms ecosystem

The repositories that make up AnsibleForms:

| Repository | Description |
| ---------- | ----------- |
| [controller](https://github.com/ansibleforms/ansibleforms) | The Controller: self-service forms, Designer, REST API and jobs |
| [installer](https://github.com/ansibleforms/installer) | Installs or upgrades a Controller, Runner or Builder in one command |
| [docker](https://github.com/ansibleforms/docker) | Docker Compose setup for the Controller, with MySQL and samples |
| [helm-charts](https://github.com/ansibleforms/helm-charts) | Helm chart for the Controller and its database on Kubernetes |
| [runner](https://github.com/ansibleforms/runner) | The Runner: runs the Controller's playbooks and workflows in containers |
| [builder](https://github.com/ansibleforms/builder) | The Builder: builds the Ansible execution environments |
| [rte](https://github.com/ansibleforms/rte) | Ready-made Ansible execution environments: base, core and full |
| [website](https://github.com/ansibleforms/website) | Source of the documentation at ansibleforms.com |

## Contributing

Contributions are welcome. Start with these files:

- [CONTRIBUTING.md](CONTRIBUTING.md): how to build and test it, the socket contract, and how it is released
- [CHANGELOG.md](CHANGELOG.md): the changes in every release
- [SECURITY.md](SECURITY.md): how to report a security issue

## License

[GPL-3.0](LICENSE).
