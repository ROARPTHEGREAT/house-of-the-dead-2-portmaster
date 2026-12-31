# Building the program

`port/hotd2/hotd2.aarch64` is [hotd2-re](https://github.com/GitFist/hotd2-re) (MIT) with `hotd2-handheld.patch` applied.
You need Git, Python 3, [Zig 0.14.1](https://ziglang.org/download/) and the SDL2 headers. No game files are needed.
The device's own SDL2 is used at run time.

```
git clone https://github.com/zedhqx4/hotd2-re
cd hotd2-re
git checkout 90538bc7798fd2f020bfe117378d8a0e5692bcc4
git apply --whitespace=nowarn ../hotd2-handheld.patch
python build.py <path to zig> <SDL2 include folder> arm64
```

The result is `build-arm64/hotd2`. It needs glibc 2.30 or newer.

## What the patch changes

- An OpenGL ES 3.0 renderer
- A build for ARM64 Linux with Zig, using the device's SDL2
- Models and textures of coming scenes are loaded in the background
- One game frame per screen refresh on panels close to 60 Hz
- Less memory copying per frame
- Update checks and downloads are removed, and no online server is set
