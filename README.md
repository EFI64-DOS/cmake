# Guest CMake

The command-line port builds a static x86-64 Linux ELF for the EFI64-DOS
Linux personality. The host needs CMake, Ninja, LLVM tools, Python 3 and
Zig with the x86_64-linux-musl target. Keep Kitware's checkout in
`cmake/upstream`. The workspace build used revision
`8f8a198667e783d5b3129a64a2f69d5e09828a02`.

From the workspace run `cmake/build.sh`, then enable Guest CMake under
menuconfig. The direct image includes GNU Make, `/usr/bin/cmake`, modules,
templates and notices from `build/cmake-guest/stage`. The compiler is a
separate selection. See [the guest workspace](../system/selfhost/README.md).

The libuv adapter uses pipes and poll for level-triggered descriptor events.
Descriptors must be below 64. CMake's built-in HTTPS transfer support is
disabled. Use local sources. The port builds the cmake command only. CTest,
CPack, ccmake and the GUI have separate build targets upstream.

For the Ninja generator, stage the [guest Ninja port](../ninja/README.md)
and use `-G Ninja -DCMAKE_MAKE_PROGRAM=/usr/bin/ninja`. The libuv adapter
checks tracked children with nonblocking waitpid while they are active,
so a missing SIGCHLD wakeup cannot stall Ninja version detection.
