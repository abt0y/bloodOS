# BloodOS

**A tiny hosted operating system written in Blood.**

BloodOS is a teaching-scale, userspace operating system implemented entirely in the [Blood](https://github.com/anomalyco/blood) programming language. It runs as a single program on Linux and gives you a real shell, processes, pipes, and an in-memory filesystem — all without bare metal or a bootloader.

```
hostos$ mkdir /home
hostos$ cd /home
hostos$ echo "hello hosted world" > a.txt
hostos$ cat a.txt | grep hello | upper
HELLO HOSTED WORLD
hostos$ spin &
[bg] 14
hostos$ ps
```

---

## What it is

| Component | Description |
|-----------|-------------|
| **Kernel** | Round-robin scheduler, process table, blocking/wakeup, exit/wait/kill, pipes, syscalls |
| **VFS** | Simple in-memory filesystem |
| **Shell** | Basic `sh` with pipes (`\|`), redirection (`< > >>`), background jobs (`&`), quotes |
| **Userland** | `echo`, `cat`, `wc`, `grep`, `upper`, `head`, `yes`, `spin`, `ps`, `ls`, `mkdir`, `rm`, `kill`, `true`/`false` |

BloodOS is **not** a real bootable OS. It is a single Blood program that *simulates* an operating system while running on top of a normal Linux host. Processes are cooperative state machines scheduled by the kernel. There is no memory protection, no preemption inside a step, and no hardware drivers.

It is intentionally small and clear — ideal for learning Blood and for experimenting with a minimal process model.

---

## Quick start (Arch / Omarchy)

```sh
# 1. Install dependencies
sudo pacman -S --needed clang lld

# 2. Clone and enter
git clone https://github.com/abt0y/bloodOS.git
cd bloodOS

# 3. Verify the toolchain and packages
./verify.sh

# 4. Run the hosted OS
./run.sh
```

At the `hostos$` prompt try:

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
kill <pid>
exit
```

Replay a scripted session:

```sh
./run.sh -x < hostos/demo.txt
```

---

## Requirements

- **CPU**: x86-64-v3 (Intel Haswell / AMD Zen or newer). Older CPUs work via QEMU user-mode emulation.
- **OS**: Linux (tested on Ubuntu 24.04; scripts target Arch / Omarchy).
- **Toolchain**: system `clang` + `lld`.
- **Blood**: the project ships Blood 0.0.23 inside `.blood/`.

Run the doctor script first:

```sh
./doctor.sh
```

If it reports **emulation**, install `qemu-user` and the scripts will handle the rest.

---

## Browser and Android releases

The `0.0.23` app bundles are:

- **PWA:** `bloodos-pwa-0.0.23.zip` — static browser app with an install manifest and
  service worker. Extract it and serve the `bloodos-pwa/` directory from HTTPS
  (or `localhost` for testing), then open it in a compatible browser and choose
  **Install app** / **Add to Home Screen**. To update, replace the hosted files
  and reload; clear the site's stored data if an older cached copy remains.
- **Android:** `BloodOS-0.0.23.apk` — native Android app. Download the APK from
  the publisher's release location, open it on the device, and approve
  installation from that source if Android asks. Updates require the same
  signing certificate; if Android rejects an update as incompatible, back up
  anything needed and uninstall the previous build before installing.

The files are present in the local `releases/` folder, but that folder is
untracked. No public `0.0.23` release or tag was found, so published download
URLs and publisher-verified SHA-256 checksums are **TBD**. The included Android
source manifest declares API 23 minimum and API 34 target; the APK's own SDK
metadata could not be independently inspected here. See
[the detailed release notes](documentation.md#bloodos-0023-app-releases).

---

## Project layout

```
bloodOS/
├── AGENTS.md         # Agent routing
├── map/              # ICM system map and change-impact index
├── hostos/           # The hosted OS itself
│   ├── kernel.blood
│   ├── vfs.blood
│   ├── shell.blood
│   ├── user.blood
│   ├── abi.blood
│   └── ...
├── blood-demo/       # Minimal Blood example package
├── trial/            # Additional example code
├── neg/              # Negative tests (compiler must reject)
├── scripts/          # Environment helpers
├── .github/          # Agent skill and CI workflows
├── .blood/           # Bundled Blood 0.0.23 toolchain
├── verify.sh         # Run all checks
├── run.sh            # Launch hostos
├── doctor.sh         # CPU / environment check
└── documentation.md  # Detailed setup notes
```

---

## Using the Blood toolchain yourself

```sh
# Load the environment (bash)
. scripts/blood-env.sh

# Check / test / run a package
cd blood-demo
blood check .
blood test .
blood run .

# Create your own package
blood new myapp
cd myapp
blood test
blood run
```

`blood guide list` shows the built-in offline manual.

---

## What works and what does not

**Works**
- Cooperative multitasking with pipes and redirection
- In-memory filesystem (`mkdir`, `ls`, `cat`, redirection)
- Background jobs + `ps` + `kill`
- Clean test suite (9 tests for hostos)
- Fast incremental checks via Blood’s cache

**Limits**
- Everything lives in memory — gone on exit
- No memory isolation between processes
- Programs are compiled into the kernel binary
- No real signals, variables, globbing, or command history
- Pipe capacity is tiny (16 bytes)
- Blood itself is still pre-alpha

BloodOS is a **teaching and experimentation tool**, not production software.

---

## Why Blood?

Blood is a new systems language from Anomaly (the team behind OpenCode). It features:

- Memory safety without a garbage collector or lifetime annotations
- Effect system (`needs` / `fails`) so functions declare what they touch
- Extremely fast incremental type checking
- Native + WebAssembly targets

BloodOS shows that even at version 0.0.23 you can already build a non-trivial program with a scheduler, VFS, and shell.

---

## License & status

This repository is a packaging and adaptation of an early Blood demonstration for Arch Linux. Blood itself is MIT-licensed and still in early pre-alpha.

Do not use BloodOS or Blood for production work.

---

## Links

- [Blood language](https://github.com/anomalyco/blood)
- [This repository](https://github.com/abt0y/bloodOS)
- Detailed setup: [documentation.md](documentation.md)
- Repository map: [map/AGENTS.md](map/AGENTS.md)
- Original testing notes: [TESTING-REPORT.md](TESTING-REPORT.md)

```sh
./run.sh
# welcome to the machine
```
