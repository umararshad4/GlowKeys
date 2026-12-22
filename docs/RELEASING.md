# Shipping GlowKeys

Each pull request and push to main runs the macOS build and tests. A version tag triggers packaging and publication. Only the publish job can write releases.

1. Add user-visible changes to **Unreleased** in [the changelog](../CHANGELOG.md). Use Added, Changed, Fixed or Removed headings with bullet points.
2. On a clean branch, run `python3 scripts/prepare.py patch`. Choose `patch` for fixes, `minor` for compatible features and `major` for breaking changes. This updates VERSION, dates the pending notes in UTC and updates the website download buttons and release notes link.
3. Run `scripts/release.sh "v$(cat VERSION)"` on Apple silicon. Check the ZIP, checksum, version and extracted release notes in build. Check the dragon, KING tag, sliders, custom layout, pause and restore on hardware. If hardware testing is incomplete, record the gap in the notes.
4. Review and merge the version and changelog changes to main. Confirm the Build and release check passes.
5. From the reviewed main commit, run the following.

```sh
tag="v$(cat VERSION)"
git tag -a "$tag" -m "GlowKeys $tag"
git push origin "$tag"
```

6. Check the [workflow](https://github.com/umararshad4/GlowKeys/actions/workflows/release.yml) and run `gh release view "$tag"`. Download both assets and run `shasum -a 256 -c GlowKeys-*.zip.sha256` in an empty download directory containing those files.

The tag must match VERSION. Exactly one matching changelog section with at least one bullet is required. Published tags stay fixed. Ship corrections as a new patch. No developer certificate or notarization credentials are stored in this project.

## README artwork

Run `scripts/demo.sh` with FFmpeg installed to render the preview directly from the AppKit scene. Inspect both images before committing them. The demo build uses a separate entry path and never installs a system tray item.

## When a hosted runner is delayed

For a queued run with no reported failure, you can publish from a clean Apple silicon clone of the reviewed main commit. Run the full local release check first. Never use this path to skip a failing check. Push the annotated tag as above, then run the following if the release is still missing.

```sh
scripts/release.sh "$tag"
gh release create "$tag" --verify-tag --title "GlowKeys $tag" \
  --notes-file build/notes.md "build/GlowKeys-${tag#v}-arm64.zip" \
  "build/GlowKeys-${tag#v}-arm64.zip.sha256"
```

The tag workflow still runs the tests and packaging checks. If the release already exists, it verifies the published ZIP against the checksum and leaves the assets in place.

## Theme previews and website

The app and marketing page share `site/themes.json`. Keep preset order in sync with the numbered previews. Run `scripts/previews.sh` with FFmpeg after a scene or preset change. The app bundles the still images only. Update the studio capture when the interface changes.

The website uses direct uploads to Cloudflare Pages. From an authenticated checkout, run `npx wrangler pages deploy site --project-name glowkeys --branch preview` for a preview. Check the search, filters, player, release links, and narrow screens. Once the published ZIP and checksum pass step 6, publish the reviewed commit with the same command using `--branch main`. Verify [production](https://glowkeys-1hk.pages.dev/) independently.
