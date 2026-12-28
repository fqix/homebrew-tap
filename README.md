# fqix/homebrew-tap

Homebrew tap for [Theseus](https://github.com/fqix/theseus), a Kubernetes desktop app. Needs macOS 13 or later.

```bash
brew install --cask fqix/tap/theseus
```

If `Theseus.app` is already in `/Applications` (from the install script or the `.dmg`), quit it and have Homebrew replace it. Your connections and settings stay:

```bash
brew install --cask --force fqix/tap/theseus
```

Theseus is not signed with an Apple Developer ID. The cask checks the download's SHA-256, then removes the quarantine attribute, so macOS does not check the app on first launch.

Theseus updates itself; `brew upgrade` works too. To uninstall it, run `brew uninstall --cask theseus`; with `--zap`, that also removes its settings, saved connections and the cluster network's system service.

## Maintenance

After a release of Theseus is published, start the [cask workflow](.github/workflows/cask.yml), which updates the cask, tests it and pushes the new version. It also looks for a new release every six hours, but GitHub turns that schedule off after 60 days without activity in this repository; `gh workflow enable` turns it on again.

```bash
gh workflow run cask.yml -R fqix/homebrew-tap
```
