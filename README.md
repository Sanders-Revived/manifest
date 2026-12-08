# Sanders-Revived Local Manifests

This repository contains the local manifests for building YAAP on the Motorola G5s Plus (sanders).

## How to use

1. Initialize the YAAP source tree.
   ```bash
   repo init -u https://github.com/yaap/manifest.git -b seventeen --git-lfs
   ```

2. Clone this manifest repository into `.repo/local_manifests`:
   ```bash
   git clone https://github.com/Sanders-Revived/manifest.git -b yaap-17 .repo/local_manifests
   ```

3. Sync the repositories:
   ```bash
   repo sync -c --force-sync --no-clone-bundle --no-tags
   ```

4. Apply all required patches:
   ```bash
   set -e
   for patch in $(find .repo/local_manifests -name "*.patch" | sort); do
       project="$(dirname "${patch#.repo/local_manifests/}")"
       git -C "$project" am --whitespace=nowarn "$PWD/$patch"
   done
   ```

5. Set up the build environment and start building!
   ```bash
   source build/envsetup.sh
   lunch yaap_sanders-user
   m yaap
   ```

