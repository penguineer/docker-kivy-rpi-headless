FROM python:3.10-bookworm
MAINTAINER Stefan Haun <mail@tuxathome.de>

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    wget curl patch ninja-build \
    build-essential \
    cmake \
    git \
    pkg-config libgl1-mesa-dev libgles2-mesa-dev \
    libgstreamer1.0-dev \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-bad \
    gstreamer1.0-plugins-good \
    gstreamer1.0-plugins-ugly \
    gstreamer1.0-omx-generic gstreamer1.0-alsa libmtdev-dev \
    xclip xsel libjpeg-dev \
    libfreetype6-dev libdrm-dev libgbm-dev libudev-dev libasound2-dev liblzma-dev libtiff-dev libwebp-dev \
    libopus-dev libopusfile-dev libxmp-dev libwavpack-dev \
    gir1.2-ibus-1.0 libdbus-1-dev libegl1-mesa-dev libibus-1.0-5 libibus-1.0-dev libice-dev libsm-dev libsndio-dev libwayland-bin libwayland-dev libxi-dev libxinerama-dev libxkbcommon-dev libxrandr-dev libxss-dev libxt-dev libxv-dev \
    x11proto-randr-dev x11proto-scrnsaver-dev x11proto-video-dev x11proto-xinerama-dev \
    && rm -rf /var/lib/apt/lists/*


# Use the dependency recipe from the same Kivy release as the Python package.
# Pin the tag's resolved commit as well, so moving the tag cannot change the build.
ARG KIVY_VERSION=2.3.1
ARG KIVY_COMMIT=20d74dcd30f143abbd1aa94c76bafc5bd934d5bd
ENV KIVY_DEPS_ROOT=/opt/kivy/kivy-dependencies
ENV PKG_CONFIG_PATH=/opt/kivy/kivy-dependencies/dist/lib/pkgconfig:/opt/kivy/kivy-dependencies/dist/lib64/pkgconfig
COPY patches/kivy-2.3.1-direct-kmsdrm.patch /tmp/kivy-direct-kmsdrm.patch

# Activate upstream Raspberry Pi NEON and libwebp workarounds for armhf only.
RUN mkdir -p /opt/kivy/tools \
    && cd /opt/kivy \
    && curl --fail --location --retry 3 \
        "https://raw.githubusercontent.com/kivy/kivy/$KIVY_COMMIT/tools/build_linux_dependencies.sh" \
        -o tools/build_linux_dependencies.sh \
    && patch --batch --fuzz=0 -p1 < /tmp/kivy-direct-kmsdrm.patch \
    && if [ "$(dpkg --print-architecture)" = "armhf" ]; then \
        KIVY_CROSS_PLATFORM=rpi bash tools/build_linux_dependencies.sh; \
    else \
        bash tools/build_linux_dependencies.sh; \
    fi \
    && printf '%s\n' "$KIVY_DEPS_ROOT/dist/lib" "$KIVY_DEPS_ROOT/dist/lib64" \
        > /etc/ld.so.conf.d/kivy-dependencies.conf \
    && ldconfig \
    && rm -rf "$KIVY_DEPS_ROOT/build" "$KIVY_DEPS_ROOT/download" \
        /opt/kivy/tools /tmp/kivy-direct-kmsdrm.patch

RUN python3 -m pip install Cython==0.29.37 --no-input --no-cache-dir \
    && KIVY_RPI_VERSION=3 python3 -m pip install "kivy[base]==$KIVY_VERSION" \
        --no-binary kivy --no-input --no-cache-dir

# Check the actual installed SDL binary and Kivy extension, not just CMake options.
COPY tests/check-sdl.py /tmp/check-sdl.py
RUN python3 /tmp/check-sdl.py \
    && rm /tmp/check-sdl.py
