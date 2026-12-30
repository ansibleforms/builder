# Changelog

Each release of the execution environment builder has the version of the AnsibleForms release it follows, and is published with it.
The changes made to the builder between two releases wait under Unreleased and go out with the next one.

## Unreleased

## 7.14.0

The execution environment builder of [AnsibleForms 7.14.0](https://github.com/ansibleforms/ansibleforms/releases/tag/7.14.0).

### Changed

- **The image is rebuilt every day,** under the same tags, with Alpine's security fixes.

## 7.13.0

The execution environment builder of [AnsibleForms 7.13.0](https://github.com/ansibleforms/ansibleforms/releases/tag/7.13.0).

### Changed

- **runc 1.6 and rootlesskit 3.4** in the image, newer than BuildKit's own: scanners reported a library of the older ones.

## 7.12.0

The execution environment builder of [AnsibleForms 7.12.0](https://github.com/ansibleforms/ansibleforms/releases/tag/7.12.0).

## 7.11.0

The execution environment builder of [AnsibleForms 7.11.0](https://github.com/ansibleforms/ansibleforms/releases/tag/7.11.0).

## 7.10.0

The execution environment builder of [AnsibleForms 7.10.0](https://github.com/ansibleforms/ansibleforms/releases/tag/7.10.0).

## 7.9.0

The execution environment builder of [AnsibleForms 7.9.0](https://github.com/ansibleforms/ansibleforms/releases/tag/7.9.0).

### Added

- **Its binaries:** each release also has static binaries for Linux on amd64 and arm64, with their SHA-256 sums.
- Rootless Podman: run as the container's root (`--user 0 --privileged`), the builder starts its buildkitd directly, on `overlayfs`.
- `BUILDKIT_SNAPSHOTTER`: the snapshotter of that buildkitd, when overlayfs does not suit the host.
- A registry's TLS check: a build whose registry has it off (a self-signed certificate) is pushed and signed without checking its certificate.

### Fixed

- The minimum controller is AnsibleForms 7.9.0, the first that hands builds to builders: the README said 7.8.0.

## 7.8.0

The execution environment builder of [AnsibleForms 7.8.0](https://github.com/ansibleforms/ansibleforms/releases/tag/7.8.0).

### Changed

- **Written in Go:** one binary that also signs, on Alpine; the image is 235 MB instead of 794 MB
- **Healthcheck:** the image checks itself with `ansibleforms-rte-builder health`; buildctl and cosign are no longer in it

## 7.7.0

The execution environment builder of [AnsibleForms 7.7.0](https://github.com/ansibleforms/ansibleforms/releases/tag/7.7.0).

## 7.6.0

The first release of the execution environment builder, published with the version of the latest AnsibleForms release.
It needs a controller with the Designer's execution environments and builders, AnsibleForms 7.9.0 and later:
a 7.6.0 controller does not know builders.

### Added

- **Builds the execution environment images a controller defines:** joins it, builds each image with BuildKit, pushes it to its registry
- **Signs and lists:** cosign signatures, offline, and an SBOM pushed with the image
- **Live log:** every line of a build reaches the controller's job, its secrets masked
