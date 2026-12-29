"""Check the installed graphics stack without requiring a physical display."""
import ctypes
import os
from pathlib import Path
import subprocess

os.environ["KIVY_NO_ARGS"] = "1"
os.environ["KIVY_NO_FILELOG"] = "1"
import kivy

assert kivy.__version__ == "2.3.1", kivy.__version__
root = Path(os.environ["KIVY_DEPS_ROOT"]) / "dist"
extensions = list(Path(kivy.__file__).parent.glob("core/window/_window_sdl2*.so"))
assert len(extensions) == 1, extensions
links = subprocess.check_output(["ldd", str(extensions[0])], text=True)
print(links)
assert "not found" not in links, links
sdl_links = [line for line in links.splitlines() if "libSDL2-2.0.so" in line]
assert len(sdl_links) == 1, sdl_links
sdl_path = Path(sdl_links[0].split("=>")[1].strip().split()[0]).resolve()
assert sdl_path.is_relative_to(root), sdl_path
sdl = ctypes.CDLL(str(sdl_path))
sdl.SDL_GetNumVideoDrivers.restype = ctypes.c_int
sdl.SDL_GetVideoDriver.argtypes = [ctypes.c_int]
sdl.SDL_GetVideoDriver.restype = ctypes.c_char_p
drivers = {sdl.SDL_GetVideoDriver(i).decode() for i in range(sdl.SDL_GetNumVideoDrivers())}
print("SDL video drivers:", sorted(drivers))
# SDL 2.30.7 reports KMSDRM in uppercase; normalize all driver names.
drivers = {driver.casefold() for driver in drivers}
assert "kmsdrm" in drivers, drivers
assert not drivers.intersection({"x11", "wayland"}), drivers
