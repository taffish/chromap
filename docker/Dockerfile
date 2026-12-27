ARG CHROMAP_VERSION=0.3.3
ARG CHROMAP_RUNTIME_VERSION=0.3.3-r526
ARG CHROMAP_SOURCE_SHA256=03b3ea133869ad564871c4ed98c15b41408b689709e4ed4629dfbc5797d52247
# The signed Debian repositories move. For outages use matching Debian 12 mirrors
# via the two build arguments below and verify the resulting package versions.
ARG DEBIAN_MIRROR=http://deb.debian.org/debian
ARG DEBIAN_SECURITY_MIRROR=http://deb.debian.org/debian-security

# Keep both stages on the same verified Debian 12-slim index when refreshing.
FROM debian:12-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c AS builder

ARG CHROMAP_VERSION
ARG CHROMAP_RUNTIME_VERSION
ARG CHROMAP_SOURCE_SHA256
ARG DEBIAN_MIRROR
ARG DEBIAN_SECURITY_MIRROR

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    sed -i \
      -e "s|http://deb.debian.org/debian-security|${DEBIAN_SECURITY_MIRROR}|g" \
      -e "s|http://deb.debian.org/debian|${DEBIAN_MIRROR}|g" \
      /etc/apt/sources.list.d/debian.sources; \
    for attempt in 1 2 3 4 5 6; do \
      if apt-get -o Acquire::Retries=3 update \
       && apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
            ca-certificates \
            curl \
            g++ \
            make \
            zlib1g-dev; then \
        break; \
      fi; \
      if [ "$attempt" = "6" ]; then exit 1; fi; \
      apt-get clean; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/*

COPY docker/chromap-smoke.sh /tmp/chromap-smoke.sh

WORKDIR /tmp/build/chromap

# If GitHub regenerates the archive, compare it to the release commit before updating the pin.
RUN set -eux; \
    arch="$(uname -m)"; \
    case "${arch}" in \
      x86_64|amd64) ;; \
      *) echo "Chromap ${CHROMAP_VERSION} upstream Makefile uses -msse4.1; this TAFFISH build is linux/amd64 only." >&2; exit 1 ;; \
    esac; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fsSL \
      "https://github.com/haowenz/chromap/archive/refs/tags/v${CHROMAP_VERSION}.tar.gz" \
      -o chromap.tar.gz; \
    echo "${CHROMAP_SOURCE_SHA256}  chromap.tar.gz" | sha256sum -c -; \
    tar -xzf chromap.tar.gz --strip-components=1; \
    make -j"$(nproc)"; \
    mkdir -p \
      /opt/chromap/bin \
      /opt/chromap/share/doc/chromap \
      /opt/chromap/share/licenses/chromap \
      /opt/chromap/share/man/man1 \
      /opt/chromap/share/testdata; \
    install -m 0755 chromap /opt/chromap/bin/chromap; \
    install -m 0755 /tmp/chromap-smoke.sh /opt/chromap/bin/chromap-smoke.sh; \
    install -m 0644 README.md docs/index.md docs/chromap.html /opt/chromap/share/doc/chromap/; \
    install -m 0644 chromap.1 /opt/chromap/share/man/man1/chromap.1; \
    install -m 0644 LICENSE /opt/chromap/share/licenses/chromap/LICENSE; \
    for file in kseq.h khash.h ksw.cc cxxopts.hpp; do \
      sed -n '1,/^\*\//p' "src/$file" > "/opt/chromap/share/licenses/chromap/$file.LICENSE"; \
    done; \
    install -m 0644 test/ref.fa test/read1.fq test/read2.fq /opt/chromap/share/testdata/; \
    PATH="/opt/chromap/bin:${PATH}" chromap -v 2>&1 | grep -Fx "${CHROMAP_RUNTIME_VERSION}" >/dev/null; \
    PATH="/opt/chromap/bin:${PATH}" chromap -h 2>&1 | grep -F "Fast alignment and preprocessing of chromatin profiles" >/dev/null; \
    PATH="/opt/chromap/bin:${PATH}" CHROMAP_SMOKE_TRACE=1 CHROMAP_TESTDATA_DIR=/opt/chromap/share/testdata chromap-smoke.sh

# Keep both stages on the same verified Debian 12-slim index when refreshing.
FROM debian:12-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c

ARG CHROMAP_RUNTIME_VERSION
ARG DEBIAN_MIRROR
ARG DEBIAN_SECURITY_MIRROR

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    sed -i \
      -e "s|http://deb.debian.org/debian-security|${DEBIAN_SECURITY_MIRROR}|g" \
      -e "s|http://deb.debian.org/debian|${DEBIAN_MIRROR}|g" \
      /etc/apt/sources.list.d/debian.sources; \
    for attempt in 1 2 3 4 5 6; do \
      if apt-get -o Acquire::Retries=3 update \
       && apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
            bash \
            gzip \
            libgcc-s1 \
            libgomp1 \
            libstdc++6 \
            zlib1g; then \
        break; \
      fi; \
      if [ "$attempt" = "6" ]; then exit 1; fi; \
      apt-get clean; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/chromap/bin/ /usr/local/bin/
COPY --from=builder /opt/chromap/share/doc/chromap/ /usr/local/share/doc/chromap/
COPY --from=builder /opt/chromap/share/licenses/chromap/ /usr/local/share/licenses/chromap/
COPY --from=builder /opt/chromap/share/man/man1/chromap.1 /usr/local/share/man/man1/chromap.1
COPY --from=builder /opt/chromap/share/testdata/ /usr/local/share/chromap/testdata/

RUN set -eux; \
    chromap -v 2>&1 | grep -Fx "${CHROMAP_RUNTIME_VERSION}" >/dev/null; \
    chromap -h 2>&1 | grep -F "Fast alignment and preprocessing of chromatin profiles" >/dev/null; \
    chromap -h 2>&1 | grep -F -- "--preset" >/dev/null; \
    chromap -h 2>&1 | grep -F -- "--summary" >/dev/null; \
    chromap -h 2>&1 | grep -F -- "--pairs" >/dev/null; \
    ldd "$(command -v chromap)" | grep -F "libgomp" >/dev/null; \
    ldd "$(command -v chromap)" | grep -F "libz" >/dev/null; \
    chromap-smoke.sh

WORKDIR /root

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=chromap
