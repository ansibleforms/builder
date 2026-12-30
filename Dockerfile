# The AnsibleForms Execution Environment Builder : builds the execution environment images an
# AnsibleForms controller defines and pushes them to their registry. One Go binary, which also
# signs (no cosign binary), and a rootless BuildKit, on Alpine. No python, no ansible : what it
# builds brings its own.
#
#   docker run -d --name af-builder \
#     --security-opt seccomp=unconfined --security-opt apparmor=unconfined \
#     -e CONTROLLER_URL=https://forms.example.com -e RTE_TOKEN=<at least 16 characters> \
#     -e RTE_JOIN_TOKEN=afj_... -e RTE_NAME=builder-1 \
#     -v af-builder:/home/node/work ghcr.io/ansibleforms/ansibleforms-rte-builder
#
# The two security options let its rootless buildkitd make the user namespaces it builds in ;
# with BUILDKIT_HOST naming another BuildKit they are not needed. Under rootless Podman, add
# --user 0 --privileged : the builder then starts buildkitd directly as the container's root, which
# is the host user's own unprivileged id (see the README).

# BuildKit's buildkitd, pinned like the base ; Dependabot proposes new pins. buildctl is left out :
# the builder speaks to buildkitd with its Go client. The runc and rootlesskit of this image are
# not taken : BuildKit ships older ones, whose libraries scanners report
FROM moby/buildkit:v0.35.2-rootless AS buildkit

# rootlesskit from its own release, the archive checked against its SHA-256 (Alpine's is older).
# The Updates workflow of ansibleforms/ansibleforms proposes new versions, checksums included
FROM --platform=$BUILDPLATFORM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS rootlesskit
ARG TARGETARCH
ARG ROOTLESSKIT_VERSION=3.4.0
ARG ROOTLESSKIT_SHA256_AMD64=1a0a0f65c557f0a4af408e2843b9d6ffbef7a14b31b97e8a0d1c42a8339a736a
ARG ROOTLESSKIT_SHA256_ARM64=024c5ec14d5f90d1db5afc0498c0bad6aa7fa66d5a5b02d30608f6b01e448e4a
RUN case "$TARGETARCH" in \
      amd64) arch=x86_64 ; sum="$ROOTLESSKIT_SHA256_AMD64" ;; \
      arm64) arch=aarch64 ; sum="$ROOTLESSKIT_SHA256_ARM64" ;; \
      *) echo "no rootlesskit for $TARGETARCH" ; exit 1 ;; \
    esac \
 && wget -qO /tmp/rootlesskit.tar.gz "https://github.com/rootless-containers/rootlesskit/releases/download/v${ROOTLESSKIT_VERSION}/rootlesskit-${arch}.tar.gz" \
 && echo "$sum  /tmp/rootlesskit.tar.gz" | sha256sum -c - \
 && tar xzf /tmp/rootlesskit.tar.gz -C /usr/local/bin rootlesskit

# the builder, compiled once on the build host for each target architecture (no emulation)
FROM --platform=$BUILDPLATFORM golang:1.27-trixie@sha256:9e90ede802d84ae4c908cea5ebd9751386bd5c925d94e51c45b38844341e4e50 AS build
ARG TARGETOS TARGETARCH
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY main.go ./
COPY internal ./internal
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -ldflags "-s -w" -o /out/ansibleforms-rte-builder .

FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

ARG VERSION=
LABEL org.opencontainers.image.source="https://github.com/ansibleforms/builder" \
      org.opencontainers.image.url="https://ansibleforms.com" \
      org.opencontainers.image.title="AnsibleForms Execution Environment Builder" \
      org.opencontainers.image.description="Builds the execution environment images an AnsibleForms controller defines, and pushes them to their registry" \
      org.opencontainers.image.licenses="GPL-3.0" \
      org.opencontainers.image.version="${VERSION}"

# tini as PID 1 ; runc, which buildkitd runs a build's steps with ; shadow-uidmap's newuidmap and newgidmap, which rootlesskit maps the user's
# subordinate ids with, given the one capability each needs instead of setuid root (a setuid
# newuidmap is refused writing the map in a container) ; fuse-overlayfs for a kernel whose
# overlayfs a user namespace may not mount. The user keeps the name node and the uid 1000 of the
# Node.js images before, so an existing volume at /home/node/work still fits.
RUN apk upgrade --no-cache \
 && apk add --no-cache tini ca-certificates runc shadow-uidmap fuse3 fuse-overlayfs libcap-setcap \
 && chmod u-s /usr/bin/newuidmap /usr/bin/newgidmap \
 && setcap cap_setuid+ep /usr/bin/newuidmap \
 && setcap cap_setgid+ep /usr/bin/newgidmap \
 && apk del --no-cache libcap-setcap \
 && addgroup -g 1000 node \
 && adduser -D -u 1000 -G node -s /bin/sh node \
 && echo "node:100000:65536" > /etc/subuid \
 && echo "node:100000:65536" > /etc/subgid

COPY --from=buildkit /usr/bin/buildkitd /usr/local/bin/
COPY --from=rootlesskit /usr/local/bin/rootlesskit /usr/local/bin/
COPY --from=build /out/ansibleforms-rte-builder /usr/local/bin/ansibleforms-rte-builder

# its spool, its builds' files and its buildkitd's cache : keep them on a volume. USER : how
# buildkitd knows it runs rootless ; XDG_RUNTIME_DIR : its run files
RUN mkdir -p /home/node/work/run && chown -R node:node /home/node/work && chmod 700 /home/node/work/run
ENV USER=node \
    HOME=/home/node \
    BUILDER_WORK_PATH=/home/node/work \
    XDG_RUNTIME_DIR=/home/node/work/run
USER node
WORKDIR /home/node
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 CMD ["ansibleforms-rte-builder", "health"]
ENTRYPOINT ["/sbin/tini", "--", "ansibleforms-rte-builder"]
