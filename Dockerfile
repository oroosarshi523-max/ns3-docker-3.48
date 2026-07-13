# syntax=docker/dockerfile:1.7

FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
ARG NS3_VERSION=3.48
ARG NS3_UID=10001
ARG NS3_GID=10001

ENV NS3_HOME=/opt/ns-${NS3_VERSION}
ENV CCACHE_DIR=/home/ns3/.cache/ccache
ENV CCACHE_MAXSIZE=2G
ENV CCACHE_COMPRESS=true

RUN rm -f /etc/apt/apt.conf.d/docker-clean \
    && printf 'Binary::apt::APT::Keep-Downloaded-Packages "true";\n' \
        > /etc/apt/apt.conf.d/keep-cache

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        bzip2 \
        ca-certificates \
        ccache \
        cmake \
        curl \
        ninja-build \
        pkg-config \
        python3 \
        python3-dev \
        tar

RUN groupadd --gid "${NS3_GID}" ns3 \
    && useradd \
        --uid "${NS3_UID}" \
        --gid "${NS3_GID}" \
        --create-home \
        --shell /bin/bash \
        ns3

WORKDIR /opt

RUN curl \
        --fail \
        --location \
        --retry 3 \
        --retry-delay 2 \
        --output "ns-${NS3_VERSION}.tar.bz2" \
        "https://www.nsnam.org/releases/ns-${NS3_VERSION}.tar.bz2" \
    && tar -xjf "ns-${NS3_VERSION}.tar.bz2" \
    && rm "ns-${NS3_VERSION}.tar.bz2" \
    && chown -R ns3:ns3 "${NS3_HOME}"

USER ns3
WORKDIR ${NS3_HOME}

RUN ./ns3 configure \
        --build-profile=default \
        --enable-examples \
        --enable-tests \
        -- \
        -G Ninja \
        -DCMAKE_C_COMPILER_LAUNCHER=/usr/bin/ccache \
        -DCMAKE_CXX_COMPILER_LAUNCHER=/usr/bin/ccache

RUN --mount=type=cache,id=ns3-ccache,target=/home/ns3/.cache/ccache,sharing=locked,uid=10001,gid=10001,mode=0775 \
    ccache --zero-stats \
    && cmake \
        --build cmake-cache \
        --parallel "$(nproc)" \
    && ccache --show-stats

RUN ./ns3 run hello-simulator

CMD ["/bin/bash"]

