<p align="center">
  <img src="assets/logo.png" width="128" alt="ClipMac logo">
</p>

<h1 align="center">ClipMac</h1>

<p align="center">Free clipboard manager for Mac. Clipboard history like <b>Win + V</b> on Windows.<br><a href="https://sadulla-dev.github.io/ClipMac/">sadulla-dev.github.io/ClipMac</a></p>

<p align="center">
  <img src="assets/screenshots/popup.png" width="450" alt="ClipMac popup">
</p>

Press **`Cmd + Shift + V`**, pick an item, and it is pasted right away. ClipMac remembers text, links, images and screenshots. Everything stays on your Mac.

## Requirements

- macOS 14 Sonoma or later
- Apple Silicon or Intel Mac
- [Homebrew](https://brew.sh)

## Install

**1. Install with Homebrew**

```bash
brew install --cask sadulla-dev/tap/clipmac
```

**2. Open ClipMac**

```bash
open -a ClipMac
```

A ClipMac icon appears in the menu bar.

**3. Allow ClipMac to paste**

ClipMac needs permission to paste the item you pick.

1. Open **System Settings → Privacy & Security**.
2. Open **Device Control and Data Access** (called **Accessibility** on macOS 15 and earlier).
3. Turn on **ClipMac**. If it is not in the list, click **+**, choose **Applications → ClipMac**, then turn it on.

<p align="center">
  <img src="assets/screenshots/accessibility.png" width="500" alt="Allow ClipMac in System Settings">
</p>

**4. (Optional) Start at login**

Press `Cmd + Shift + V`, click ⚙️, then turn on **Launch at login**.

## Use

| Action | How |
|---|---|
| Open history | `Cmd + Shift + V` |
| Paste an item | Click it, or select with `↑` `↓` and press `Enter` |
| Search | Just start typing |
| Delete one item | Hover and click **×** |
| Clear history | Click 🗑, then **Confirm** (pinned items stay) |
| Pin an item | `Option + P` |
| Settings / Quit | ⚙️ / ⏻ in the top bar |
| Close | `Esc` |

<p align="center">
  <img src="assets/screenshots/delete.png" width="450" alt="Delete one item">
  <br><br>
  <img src="assets/screenshots/clear-all.png" width="450" alt="Clear history">
</p>

**Screenshots:** every screenshot you take (`Cmd + Shift + 3`, `4` or `5`) is added to ClipMac automatically, even when macOS saves it as a file. The first time, macOS may ask to let ClipMac access your Desktop: click **Allow**. You can turn this off in ⚙️ → **General** → **Add screenshots to history**.

## Update or remove

ClipMac checks for updates on its own. To check now: ⚙️ → **General** → **Check Now**.

```bash
brew upgrade --cask --greedy clipmac   # update with Homebrew
brew uninstall --cask clipmac          # remove
```

## Troubleshooting

**Items are copied but not pasted.** In **Device Control and Data Access** (or **Accessibility**), select ClipMac, click **−** to remove it, then add it again with **+**.

**`Cmd + Shift + V` does nothing.** Another app may use the same shortcut. Click ⚙️ → **General** and pick a different shortcut.

## License

MIT. See [LICENSE](LICENSE).
