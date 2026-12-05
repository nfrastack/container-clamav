# SPDX-FileCopyrightText: © 2026 Nfrastack <code@nfrastack.com>
#
# SPDX-License-Identifier: MIT

ARG \
    BASE_IMAGE

FROM ${BASE_IMAGE}

LABEL \
        org.opencontainers.image.title="ClamAV" \
        org.opencontainers.image.description="Antivirus Scanner" \
        org.opencontainers.image.url="https://hub.docker.com/r/nfrastack/clamav" \
        org.opencontainers.image.documentation="https://github.com/nfrastack/container-clamav/blob/main/README.md" \
        org.opencontainers.image.source="https://github.com/nfrastack/container-clamav.git" \
        org.opencontainers.image.authors="Nfrastack <code@nfrastack.com>" \
        org.opencontainers.image.vendor="Nfrastack <https://www.nfrastack.com>" \
        org.opencontainers.image.licenses="MIT"

ARG     \
        CLAMAV_VERSION="clamav-1.5.5" \
        CLAMAV_REPO_URL="https://github.com/Cisco-Talos/clamav" \
        GIT_SHA


COPY CHANGELOG.md /usr/src/container/CHANGELOG.md
COPY LICENSE /usr/src/container/LICENSE
COPY README.md /usr/src/container/README.md

ENV \
    CONTAINER_ENABLE_SCHEDULING=TRUE \
    CONTAINER_ENABLE_LOGROTATE=TRUE \
    IMAGE_NAME="nfrastack/clamav" \
    IMAGE_REPO_URL="https://github.com/nfrastack/container-clamav/"

EXPOSE 3310

RUN echo "" && \
    set -a && \
    eval "$(nfx info)" && \
    BUILD_ENV=" \
                container/CONTAINER_ENABLE_SCHEDULING=TRUE \
            " \
            && \
    nfx build log image && \
    CLAMAV_BUILD_DEPS_ALPINE=" \
                                build-base \
                                bzip2-dev \
                                cargo \
                                check-dev \
                                cmake \
                                curl-dev \
                                git \
                                json-c-dev \
                                libmspack-dev \
                                libmilter-dev \
                                openssl-dev \
                                libxml2-dev \
                                linux-headers \
                                ncurses-dev \
                                pcre2-dev \
                                python3 \
                                samurai \
                                zlib-dev  \
                            " \
                        && \
    CLAMAV_RUN_DEPS_ALPINE=" \
                                check \
                                libgcc \
                                libstdc++ \
                                json-c \
                                libcurl \
                                libbz2 \
                                libmspack \
                                libmilter \
                                libxml2 \
                                openssl \
                                pcre2 \
                                zlib \
                            " \
                        && \
    \


    nfx user add --uid 3310 --gid 3310 --group clamav --home /var/lib/clamav --shell /sbin/nologin clamav && \
    nfx package update && \
    nfx package upgrade && \
    nfx package install \
                        CLAMAV_BUILD_DEPS \
                        CLAMAV_RUN_DEPS \
                        && \
    nfx build repo clone "${CLAMAV_REPO_URL}" "${CLAMAV_VERSION}" /usr/src/clamav && \
    cd /usr/src/clamav && \
    cmake \
          -G "Unix Makefiles" \
          -D CMAKE_BUILD_TYPE=MinSizeRel \
          -D CMAKE_BUILD_TYPE=None \
          -D CMAKE_INSTALL_PREFIX=/usr \
          -D CMAKE_INSTALL_LIBDIR=/usr/lib \
          -D APP_CONFIG_DIRECTORY=/etc/clamav \
          -D DATABASE_DIRECTORY=/var/lib/clamav \
          -D ENABLE_CLAMONACC=OFF \
          -D ENABLE_DOXYGEN=OFF \
          -D ENABLE_EXAMPLES=OFF \
          -D ENABLE_EXAMPLES_DEFAULT=OFF \
          -D ENABLE_EXTERNAL_MSPACK=ON \
          -D ENABLE_JSON_SHARED=ON \
          -D ENABLE_MAN_PAGES_DEFAULT=OFF \
          -D ENABLE_MILTER=ON \
          -D ENABLE_SYSTEMD=OFF \
          -D ENABLE_TESTS=OFF \
          -D HAVE_SYSTEM_LFS_FTS=0 \
          && \
    \
    make -j$(grep -c ^processor /proc/cpuinfo) && \
    make install && \
    \
    nfx build log add "ClamAV" "${CLAMAV_VERSION}" "${CLAMAV_REPO_URL}" && \
    nfx package remove \
                    CLAMAV_BUILD_DEPS \
                    && \
    nfx package cleanup && \
    nfx build sbom snapshot

COPY rootfs /

