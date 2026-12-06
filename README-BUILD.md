# Build the patched InputConfig in the cloud (no Xcode on your Mac)

This folder is a ready-to-push copy of InputConfig 1.11 (commit `6f7262b`)
with the **Nyko Wireless Core Tier A patch already applied**.

The patch makes axes 4 and 5 — your right stick — decode as a bipolar
stick (centre 0, full −1 to +1) instead of unipolar triggers (rest 0.50,
only `+` direction). It is keyed on your pad only: VID `0x1949`,
PID `0x0402`, firmware 1.1.11.

You do **not** need Xcode on your Mac for this route. GitHub builds it
on a real Mac in the cloud and you download the finished app.

## What you need

- A free GitHub account (github.com — sign up with an email, no payment).
- This folder, on your Mac. It is 367 files, about 74 MB without the
  `.git` folder. Do **not** upload the `.git` folder.
- About 15–30 minutes for the first build to run.

## Step 1 — Make a new repo on GitHub (make it PUBLIC)

1. Go to https://github.com/new and sign in.
2. Repository name: `InputConfig-Nyko` (any name works).
3. Choose **Public**. This matters: public repos get GitHub Actions
   macOS builds free. On a private repo, macOS minutes count 10×
   against the free allowance.
4. Do **not** tick "Add a README", "Add .gitignore", or "Choose a license".
   Leave all three off, so the repo starts empty.
5. Click **Create repository**.

## Step 2 — Upload these files (easiest: git push from Terminal)

You already have git on your Mac, and you already cloned InputConfig
once, so this is the reliable route. GitHub's web upload only takes
100 files at a time, and this repo has 367 — use Terminal instead.

In Terminal, from **this folder** (the one containing this file):

```bash
cd ~/Desktop/inputconfig-github-build
git init
git add .
git commit -m "InputConfig 1.11 + Nyko Wireless Core Tier A patch"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/InputConfig-Nyko.git
git push -u origin main
```

Replace `YOUR-USERNAME` with your GitHub username. GitHub will ask
you to sign in — use your GitHub username and a personal access
token as the password (GitHub no longer accepts your account password
for git push). If it asks for a token: on github.com, go to
Settings → Developer settings → Personal access tokens → Tokens
(classic) → Generate new token, tick `repo`, copy it, and paste it
as the password. It is only used for this one push.

**If Terminal really isn't an option:** on the new repo page, click
"uploading an existing file", drag in the files in batches of under
100, and repeat until all 367 are there. Make sure the
`.github/workflows/build-macos.yml` file is included — without it,
nothing builds. This way is slow; the Terminal way above is better.

## Step 3 — Run the build

1. On your repo page, click the **Actions** tab at the top.
2. On the left, click **Build InputConfig (Nyko patch)**.
3. Click **Run workflow** (top right), then **Run workflow** again.
4. Wait. The build takes roughly 10–20 minutes. Refresh the page;
   when the run shows a green tick, it worked. A red cross means it
   failed — click into it, scroll to the failing step, and send me
   the error lines.

## Step 4 — Download the app

1. On the finished (green) run, scroll down to **Artifacts**.
2. Download **InputConfig-Nyko-unsigned**.
3. Unzip it. You get `InputConfig.app`.
4. Move it to **Applications**. If you still have the Mac App Store
   copy of InputConfig there, move that one aside first (rename it
   to `InputConfig-AppStore.app`) — do not overwrite it.
5. **First open:** macOS will warn because this build is unsigned.
   Right-click `InputConfig.app` → **Open**, then click **Open**
   again in the warning. After that first time, it opens normally.
6. Grant **Accessibility** and **Input Monitoring** when it asks:
   System Settings → Privacy & Security → Accessibility, and
   Input Monitoring. Turn InputConfig on in both. You will be asked
   again if you ever rebuild it — that is normal, the grants are
   tied to the app's signature.

## Step 5 — Test it

1. Connect the Nyko (Home + A), open InputConfig → **Live Visualizer**.
2. **axi4 / axi5 should rest at 0.00** (they were 0.50 before) and
   swing **−1 to +1** both ways when you move the right stick.
   Buttons 6/7 should no longer be held down at rest.
3. The Activity Log should say:
   `Nyko Wireless Core (1949:0402): axes 4 and 5 are the right stick, decoded bipolar`
4. In a preset, add rows on **"axi 4 −"** and **"axi 4 +"** — the
   picker should now offer both, and both should fire when the
   right stick moves left / right. Same for axi5 up / down.
5. Regression check: with the Nyko unplugged, a normal pad's
   triggers should still offer only `+` and still read 0 to 1.

## What this build can and cannot do

- **Input side: yes.** The patch fixes the reading of the pad, so
  the Live Visualizer, presets, and keyboard/mouse mapping should
  all see the right stick correctly.
- **Virtual Controller output: maybe not.** The app's entitlements
  include the restricted `com.apple.developer.hid.virtual.device`.
  An unsigned cloud build does not carry that entitlement, so the
  Virtual Xbox/PS pad output is the part most likely not to work.
  Test the input side first; test virtual output second. If virtual
  output is what you need, the local Xcode build (with a free Apple
  ID signing it) is the next thing to try — the same patch, the
  same repo, `./build_and_archive.sh install` on your Mac.
- **No App Store, no updates.** This is a one-off build from your
  repo. Re-run the workflow whenever you change the code.

## If the build fails

Common causes, in order:

- **Signing error / "No signing certificate":** the workflow sets
  `CODE_SIGNING_ALLOWED=NO`, so this should not happen. If it does,
  send me the exact error lines from the "Build Release" step.
- **"Xcode_26.3.app not found":** the workflow falls back to the
  runner's default Xcode. If the default is older than Xcode 26,
  the Swift 6 code may fail — send me the `xcodebuild -version`
  output from the "Show Xcode versions" step.
- **"InputConfig.app not found":** the build may have put it
  somewhere else. Send me the last 30 lines of the "Build Release"
  step.

## Files in this bundle

- The full InputConfig 1.11 source, commit `6f7262b`, with the Tier A
  patch applied (8 files changed, 1 new:
  `InputConfig/Models/NykoWirelessCoreOverride.swift`).
- `.github/workflows/build-macos.yml` — the cloud build described above.
- `inputconfig-tier-a.patch` — a copy of the patch itself, for reference.
- This file, `README-BUILD.md`.
