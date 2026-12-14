# Building engine3 on Windows

engine3 (MMOEngine) can be built on Windows with **clang-cl** and **CMake** using
**vcpkg** for the third-party dependencies. The Unix build is unchanged.

## Prerequisites

- Visual Studio 2022 (or Build Tools) with the MSVC x64 toolchain, Windows SDK
  and the CMake/Ninja components
- LLVM/clang for Windows (`clang-cl` on `PATH`)
- CMake 3.20 or newer
- [vcpkg](https://github.com/microsoft/vcpkg) with `VCPKG_ROOT` pointing at it
- A Java runtime (needed by `idlc` to generate the ORB sources)

## Configure and build

From `Core3/MMOCoreORB/utils/engine3/MMOEngine`, in an **x64 Developer Command
Prompt** (so the MSVC/Windows SDK environment is available to clang-cl):

```bat
cmake --preset windows-clang-cl
cmake --build --preset windows-clang-cl
```

The dependencies are declared in `vcpkg.json` and installed automatically by
vcpkg on the first configure. The result is
`lib\win32\engine3.lib`.

Use `windows-clang-cl-debug` for a debug build.

## Notes

- Lua is pinned to 5.3 in `vcpkg.json` (the code targets the Lua 5.3 API).
- Berkeley DB 5.3.28 is downloaded from Oracle and built from source at
  configure time (`build/cmake/Modules/BerkeleyDB53.cmake`), matching the
  Berkeley DB version used on Linux so database environments are compatible
  between platforms.
- The concurrent queues use Boost.Lockfree by default. Configure with
  `-DUSE_MOODYCAMEL_QUEUE=ON` (or use the `windows-clang-cl-moodycamel`
  preset) to use the vendored moodycamel queue instead, which removes the
  Boost.Lockfree dependency entirely.
- The pthreads API is provided by PThreads4W (vcpkg port `pthreads`), the
  same threading model the legacy Windows build used.
- `testsuite3`, the multimmap kernel memory protection layer, the gdb stub
  and the child-process watchdog are Unix-only and are not built on Windows.
- The Linux/macOS build still uses `cmake -S . -B build && cmake --build build`.
