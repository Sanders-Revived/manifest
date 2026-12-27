# MSM8953-Revived Local Manifests

This repository contains common local manifests and device selections for building LineageOS-based ROMs for Motorola sanders and deen.

## How to use

1. Initialize your ROM source tree (e.g. LineageOS 24.0).
   ```bash
   repo init -u https://github.com/LineageOS/android.git -b lineage-24.0 --git-lfs --depth=1
   ```

2. Clone this manifest repository into `.repo/local_manifests`:
   ```bash
   git clone https://github.com/MSM8953-Revived/manifest.git -b 17.0 .repo/local_manifests
   ```

3. Select your device from the ROM source root. The script writes `.repo/local_manifests/device.xml`, enables the matching patches, and applies them to their projects. Run it after `repo sync`:
   ```bash
   .repo/local_manifests/script.sh sanders
   # or
   .repo/local_manifests/script.sh deen
   ```
   To target another local manifests directory, pass it as the second argument.

4. Sync the repositories:
   ```bash
   repo sync -c -j$(nproc --all) --force-sync --no-clone-bundle --no-tags
   ```

5. Run the selector from step 3 again after sync to apply selected patches. Sanders gets the build and recovery patches plus NFC; Deen gets only NFC. The NFC patches:
   `packages/modules/Nfc/0001-nfcnci-make-tag-presence-delay-configurable.patch`
   and
   `packages/apps/Settings/0002-settings-add-nfc-tag-presence-delay-control.patch`.
   It defaults to 1000 ms and exposes the delay under NFC and payments settings.

6. Set up the build environment and start building!
   ```bash
   source build/envsetup.sh
   breakfast sanders user
   m bacon
   ```
   For Deen, use `breakfast deen user`.

