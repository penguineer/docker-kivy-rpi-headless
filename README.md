# docker-kivy-rpi-headless

> Docker base-image for headless [Kivy](https://kivy.org/) applications on a [Raspberry Pi](https://www.raspberrypi.org/)

This image builds SDL with KMSDRM and OpenGL ES support to run Kivy directly on a Linux display without an X11 or Wayland server. It uses the dependency build script from the pinned Kivy release with a small patch to select the graphics backends.

This image contains the necessary dependencies and matching SDL libraries to run a Kivy app without a graphics environment (headless).


## How to Use

### Dockerfile

This image is intended to be used as a base-image for Kivy applications:

```
FROM mrtux/kivy-rpi-headless:2.3.1-bookworm-1
```

### Requirements

The requirements [Cython](https://cython.org/) and [Kivy](https://kivy.org/) are already satisfied by this container.
Especially Kivy has been compiled with regard the SDL libraries, so it should not be overwritten.

The following requirements are safe and will match the installation in the container:
```
Cython==0.29.37
Kivy==2.3.1
```

Keep Kivy pinned to the installed version to avoid replacing the custom build. The example image tag assumes a release has been published. For direct display access, the container needs access to the host DRM and input devices; set `SDL_VIDEODRIVER=kmsdrm` if explicit driver selection is needed.

The build checks that Kivy links to the bundled SDL and that KMSDRM is present without X11 or Wayland. A physical display and touch test on the target Raspberry Pi is still required.

## Maintainers

* Stefan Haun ([@penguineer](https://github.com/penguineer))


## Contributing

PRs are welcome!

If possible, please stick to the following guidelines:

* Keep PRs reasonably small and their scope limited to a feature or module within the code.
* If a large change is planned, it is best to open a feature request issue first, then link subsequent PRs to this
  issue, so that the PRs move the code towards the intended feature.


## License

MIT © 2022 Stefan Haun and contributors
