# Running this project on Arch Linux (Omarchy)

The package holds the Blood 0.0.23 toolchain and four things written in Blood:
`hostos/` (a small operating system that runs as one program), `blood-demo/`,
`trial/` and `neg/` (programs the compiler must reject).

It was tested on Ubuntu 24.04 with Clang 23.1.7 set up like a system compiler.
It has **not** been run on a real Arch or Omarchy machine.

## 1. Check your CPU

The Blood toolchain is built for x86-64-v3 (Intel Haswell or AMD Zen, or newer).

```sh
./doctor.sh
```

If it says **native**, skip to step 2.

If it says **emulation**, your CPU (or virtual CPU) is older. That is fine:

```sh
sudo pacman -S --needed qemu-user
```

The scripts then run the compiler under QEMU and build your programs for
baseline x86-64, so the programs themselves run directly on your CPU. The
compiler is noticeably slower this way. Without this, you see
`CPU ISA level is lower than required`.

**In a virtual machine?** `doctor.sh` tells you. If the host computer is
Haswell/Zen or newer, set the VM's CPU type to *host* (host passthrough in
virt-manager or QEMU: `-cpu host`), restart the VM, and you get native speed
with no emulation.

## 2. Install Clang

Open a terminal (`Super + Return`). First update Omarchy the Omarchy way
(menu: *Update > Omarchy*, or the command below). Omarchy blocks a plain
`pacman -Syu`.

```sh
omarchy update
sudo pacman -S --needed clang lld unzip
clang --version
```

## 3. Unpack

```sh
cd ~/Downloads
unzip blood-project-arch.zip -d ~/Projects
cd ~/Projects/blood-project
```

The toolchain is in the hidden folder `.blood/` (see it with `ls -a`).
Unpack with `unzip`, which keeps the files executable.

## 4. Verify

```sh
./verify.sh
```

Every line should start with `PASS`, ending with `ALL PASSED`.

## 5. Run the hosted OS

```sh
./run.sh
```

At the `hostos$` prompt, try:

```sh
help
mkdir /home
cd /home
echo "hello hosted world" > a.txt
echo second line >> a.txt
cat a.txt | grep second | upper
cat a.txt a.txt | wc
yes | head 3
spin &
ps
```

`ps` shows the PID of `spin`. Stop it with `kill PID`, then type `exit`.

The files you create live in memory and disappear on exit. Arrow keys and
command history are not supported.

To replay a scripted session:

```sh
./run.sh -x < hostos/demo.txt
```

## 6. Use the toolchain yourself

Run this once in each new **bash** terminal, from the project folder:

```sh
. scripts/blood-env.sh
```

Then, inside a package folder:

```sh
cd blood-demo
blood check .
blood test .
blood run .
cd ..
```

To start your own package:

```sh
blood new myapp
cd myapp
blood test
blood run
```

`blood guide list` shows the built-in manual.

## 7. See the compiler reject bad code

```sh
./neg/run-negative.sh
```

Each case should show `rejected` and `exit=1`, except `d2`, which is valid code
and shows `ok: check`.

## Troubleshooting

| Problem | What to do |
|---|---|
| `blood-env: no working clang` | `sudo pacman -S --needed clang lld` |
| `Permission denied` on a script | `chmod +x run.sh verify.sh .blood/bin/* .blood/toolchains/v0.0.23/blood*` |
| `CPU ISA level is lower than required` | Step 1. For your own builds keep `BLOOD_CPU=generic` |
| `Illegal instruction` | Run `BLOOD_NO_VERDICT_CACHE=1 ./verify.sh` and report the output with `./doctor.sh` |
| You use fish or zsh | Type `bash` first. `run.sh` and `verify.sh` work from any shell |
| A newer Clang breaks the build | Install `clang21`, find it with `pacman -Ql clang21 \| grep 'bin/clang$'`, then run `BLOOD_CC=/that/path ./verify.sh` |
| Results look stale | `BLOOD_NO_VERDICT_CACHE=1 blood test .` |

Build cache is kept in `~/.cache/blood`; it is safe to delete.

## What changed from the original archive

- The bundled Clang is removed. It could not start (`libLLVM.so.19.1` was
  missing), so the scripts now use Arch's `clang`.
- Added `run.sh`, `verify.sh` and this file.
- In `hostos/`: added `help`, finished background jobs are now cleaned up, and
  one lint warning is fixed.

## Limits

Blood is pre-alpha, so do not use it for production. `hostos` is a teaching-scale
system in user space: it is not bootable, has no memory protection, and its
programs are built into the kernel.
