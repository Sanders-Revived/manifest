# Sanders-Revived Local Manifests

This repository contains the local manifests for building LineageOS (or other AOSP-based ROMs) for the Motorola G5s Plus (sanders).

## How to use

1. Initialize your ROM source tree (e.g. LineageOS 24.0).
   ```bash
   repo init -u https://github.com/LineageOS/android.git -b lineage-24.0 --git-lfs --depth=1
   ```

2. Clone this manifest repository into `.repo/local_manifests`:
   ```bash
   git clone https://github.com/Sanders-Revived/manifest.git -b 17.0-4.9-staging .repo/local_manifests
   ```

3. Sync the repositories:
   ```bash
   repo sync -c -j$(nproc --all) --force-sync --no-clone-bundle --no-tags
   ```

4. Apply all required patches:
   ```bash
   for patch in $(find .repo/local_manifests -name "*.patch" | sort); do git -C "$(dirname "${patch#.repo/local_manifests/}")" am "$PWD/$patch"; done
   ```
   *(Or individually)*:
   ```bash
   git -C build/make am "$PWD"/.repo/local_manifests/build/make/*.patch
   git -C vendor/lineage am "$PWD"/.repo/local_manifests/vendor/lineage/*.patch
   git -C system/tools/mkbootimg am "$PWD"/.repo/local_manifests/system/tools/mkbootimg/*.patch
   ```

   The same patch loop also integrates the native NFC tag presence delay:
   `packages/modules/Nfc/0001-nfcnci-make-tag-presence-delay-configurable.patch`
   and
   `packages/apps/Settings/0002-settings-add-nfc-tag-presence-delay-control.patch`.
   It defaults to 1000 ms and exposes the delay under NFC and payments settings.

5. Set up the build environment and start building!
   ```bash
   source build/envsetup.sh
   breakfast sanders user
   m bacon
   ```

