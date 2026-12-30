# Running this project on Arch Linux (Omarchy)

The repository bundles the Blood 0.0.23 toolchain and contains five Blood
packages: `hostos/` (a small operating system that runs as one program),
`blood-demo/` and `trial/` (examples), `neg/` (programs the compiler must
reject), and `bare/` (a freestanding demo).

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

## BloodOS 0.0.23 app releases

The workspace contains local copies of these release artifacts under
`releases/`:

| Platform | Artifact | What it contains |
|---|---|---|
| Browser | `bloodos-pwa-0.0.23.zip` | Static PWA: app page, OS simulation, icons, manifest and service worker |
| Android | `BloodOS-0.0.23.apk` | Android native app package |
| Android source | `BloodOS-android-src-0.0.23.zip` | Java sources, manifest and `build.sh` |

These are local, untracked files in this checkout. The Git remote has no
`0.0.23` tag or GitHub release, so a published download URL is **TBD**. No
publisher checksum file was found; publisher-verified SHA-256 values are
**TBD** as well. A locally computed hash would not establish publisher
provenance.

### Install and update the PWA

1. Obtain `bloodos-pwa-0.0.23.zip` from the publisher once a verified download
   location is available.
2. Extract the archive and host the included `bloodos-pwa/` directory on an
   HTTPS static site. For local testing, `localhost` also permits service
   workers; opening `index.html` directly as a `file://` URL does not.
3. Visit the site's URL in a browser with PWA support and choose **Install app**
   or **Add to Home Screen**.
4. To update, replace the hosted files and reload the app. If the previous
   cached version remains visible, clear that site's data and reload.

The archive includes a web manifest and a service worker that caches the app's
static resources for offline use after the first successful load.

### Install and update Android

1. Obtain `BloodOS-0.0.23.apk` from a verified publisher location when available.
2. Transfer it to the Android device, open it, and approve installation from the
   selected source if Android requests permission to install unknown apps.
3. Install a later APK over the existing app only when it has the same signing
   certificate. If Android reports a signature conflict, back up any needed
   data, uninstall the older app, and install the new APK; uninstalling can
   remove app data.

The accompanying source archive's `AndroidManifest.xml` declares package
`com.bloodos`, minimum API 23 (Android 6.0), and target API 34. Its `build.sh`
requires a JDK, Android platform `android.jar`, `aapt`, `dalvik-exchange`,
`zipalign`, and `apksigner`; it is not a Gradle project. These source settings
are not independently confirmed against the APK because Android SDK inspection
tools are not installed in this environment.

### 0.0.23 artifact summary

- The PWA archive provides an installable browser shell for the hosted OS, with
  offline static-asset caching.
- The Android archive contains a native Java app with command entry and
  interrupt/end-of-input controls.

This is a summary of the available artifacts, not a verified comparison with a
previous release. No `CHANGELOG.md` or published release notes were found.

## Cloudflare Workers Static Assets deployment

`.github/workflows/deploy-cloudflare-worker.yml` runs `./verify.sh` and
`./neg/run-negative.sh` for pull requests and pushes to `main`. After both pass,
pushes to `main` deploy only `index.html` to the existing `mainpagegiong` Worker.
A manual run can deploy from `main`; pull requests do not receive a deployment.

The root `wrangler.toml` configures the Worker for assets-only deployment from
`dist/`; the workflow passes the configured Worker name from
`CLOUDFLARE_PAGES_PROJECT`.

| Name | GitHub setting | Purpose |
|---|---|---|
| `CLOUDFLARE_API_TOKEN` | Secret | API token created with Cloudflare's [**Edit Cloudflare Workers**](https://developers.cloudflare.com/workers/ci-cd/external-cicd/github-actions/#api-token) permission and scoped to the deployment account |
| `CLOUDFLARE_ACCOUNT_ID` | Secret | Cloudflare account ID |
| `CLOUDFLARE_PAGES_PROJECT` | Repository variable | Worker name (`mainpagegiong`) |

If Wrangler reports `No access to the specified service`, verify that the API
token has the **Edit Cloudflare Workers** permission, is scoped to the account
identified by `CLOUDFLARE_ACCOUNT_ID`, and that the `mainpagegiong` Worker is
in that account. The GitHub preflight only checks that settings are non-empty;
it cannot validate Cloudflare permissions.

The workflow deliberately stages only the landing page; it does not publish
the repository, the local `releases/` directory, or app binaries to Cloudflare.
The page's release links point to the GitHub Releases page.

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
