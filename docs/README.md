# Nexaris website

This folder contains the static Nexaris landing page and its assets. It has no build step or runtime dependencies.

## Preview locally

From the repository root, run:

```sh
python3 -m http.server 8000 --directory docs
```

Then open <http://localhost:8000>.

## Publish from a separate repository

Either configure GitHub Pages in this repository to publish the `docs/` folder from the selected branch, or copy the contents of this folder into the root of the separate Pages repository when it is created.

For an organization-root site served at `https://nexaris-os.github.io/`, GitHub requires the repository to be named `nexaris-os.github.io`. A repository named `nexaris.github.io` under the `nexaris-os` organization is normally served as a project site at `https://nexaris-os.github.io/nexaris.github.io/`.

The site uses relative asset paths, so the same files work from the repository root or from a project-site subpath.

## Release and community links

The download cards link to the Nexaris GitHub Releases page. Attach the matching `.img.xz` live images, x86_64 installer `.iso` files, and their checksum files to releases so visitors can select the right device and version.

The forum links use GitHub Discussions. Enable Discussions on the `nexaris-os/nexaris` repository before publishing, or replace those links with the address of the forum you choose.
