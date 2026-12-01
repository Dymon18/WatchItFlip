# Developing WatchItFlip

## 1. Clone and set up the tools

On a Mac, run `git --version` to verify Git is available. In VS Code, press **Cmd+Shift+P**, select **Git: Clone**, and paste `https://github.com/Dymon18/WatchItFlip.git`. Choose a parent folder and open the clone. VS Code can prompt you to sign in to GitHub when you push your own changes. The public repository can be cloned without signing in. [VS Code GitHub integration](https://code.visualstudio.com/docs/sourcecontrol/github)

1. Install Java 11 or later and check it with `java -version`. Java 21 was used for this project.
2. Download **Garmin Connect IQ SDK Manager** for your Mac. Complete initial setup, download the current stable SDK, and set it as active. In **Devices**, download **Venu 3S**. The device ID is `venu3s`.
3. Install the recommended **Monkey C** extension by **Garmin** (`garmin.monkey-c`) and restart VS Code.
4. Run **Monkey C: Verify Installation**. If Java is missing in VS Code, check **Monkey C: Java Path** in User settings. If device selection is empty, confirm the Venu 3S profile is installed and selected in **Monkey C: Edit Products**.

[Garmin SDK downloads](https://developer.garmin.com/connect-iq/sdk/) · [Garmin VS Code extension](https://marketplace.visualstudio.com/items?itemName=garmin.monkey-c) · [Venu 3S device reference](https://developer.garmin.com/connect-iq/articles/device-reference/venu3s.html)

## 2. Generate a developer key once

Run **Monkey C: Generate a Developer Key** in the Command Palette. Save `developer_key.der` outside the clone and keep a private backup. The extension selects the new key automatically. To reuse a key, set **Monkey C: Developer Key Path** in VS Code User settings to the existing `.der` file. Use the same key for future updates to the app.

[Garmin signing setup](https://developer.garmin.com/connect-iq/connect-iq-basics/getting-started/)

## 3. Run either project in the simulator

| What to run | Folder to open in VS Code | Source file to select | Expected screen |
| --- | --- | --- | --- |
| Hello World | `examples/hello-world` | `source/HelloWorldApp.mc` | **Hello, Venu 3S!** |
| WatchItFlip | Repository root | `source/WatchItFlipApp.mc` | Hibiscus coin, **50 SEN**, and **TAP TO FLIP** |

Choose **Run → Run Without Debugging** with the source file open. If VS Code asks for a debugger, choose **Monkey C**. Select **Venu 3S** in the target picker. On the simulated watch, click the coin to start a flip, wait for the result, and click the upper-right button to flip again. Back exits the watch app, including during a flip.

[Garmin's first-app and simulator guide](https://developer.garmin.com/connect-iq/connect-iq-basics/your-first-app/)

## 4. Build and sideload the Venu 3S PRG from a Mac

1. Open the root of the cloned project. Run **Monkey C: Build for Device** and select **Venu 3S**. Choose **Release** when prompted and save `WatchItFlip.prg` to a local folder.
2. Dry the contacts if needed. Plug the original Garmin USB-C data and charging cable into the watch and directly into the Mac. Unlock the watch and accept any file-transfer prompt.
3. Quit Garmin Express, including its menu-bar app if present. Open **OpenMTP** and select the watch's internal storage. The Venu 3S uses MTP, which means Finder omits it from the drive list.
4. Copy `WatchItFlip.prg` into the watch's `GARMIN/APPS`. Let the transfer complete and disconnect the cable.
5. Press the upper-right button from the watch face, open the apps list, and choose **WatchItFlip**.

If the watch only charges, try a different USB port, connect without a hub, and try the included Garmin cable. A third-party cable needs data capability. If the app is absent after disconnecting, verify the target is **Venu 3S**, the destination was `GARMIN/APPS`, and the watch firmware is current. On Windows, you can use File Explorer to browse the watch's internal storage.

[Garmin sideloading guide](https://developer.garmin.com/connect-iq/connect-iq-basics/your-first-app/) · [Garmin Mac MTP support](https://support.garmin.com/en-CA/?faq=zUa4z1zKNn39o6JiqZDHNA&tab=topics) · [OpenMTP](https://openmtp.ganeshrvel.com/)

For a command-line build on macOS, set the paths below and run from the repository root.

```bash
GARMIN_SDK="/absolute/path/to/your/active/ConnectIQ-SDK"
GARMIN_KEY="/absolute/path/to/your/developer_key.der"
mkdir -p bin
"$GARMIN_SDK/bin/monkeyc" -f monkey.jungle -d venu3s -y "$GARMIN_KEY" -o bin/WatchItFlip.prg -r -w -l 3
```

[Garmin command-line setup](https://developer.garmin.com/connect-iq/reference-guides/monkey-c-command-line-setup/)

## 5. Submit to the Connect IQ Store

1. Open the main WatchItFlip project, select your permanent signing key, and run **Monkey C: Export Project**. Save the resulting `WatchItFlip.iq` package.
2. Sign in to Garmin's Connect IQ developer portal and choose **Upload an App**. Upload the `.iq` and complete the store listing, including the description, device screenshots, and other fields Garmin requests.
3. Submit the listing for review. Once Garmin approves it and it is published, install it through the Connect IQ Store. For updates, keep the manifest app ID, sign with the same developer key, and export a new package.

[Garmin submission and review](https://developer.garmin.com/connect-iq/submit-an-app/)

## 6. Commit and push changes

From your own clone, review the diff before staging changes. The repository ignores compiled packages, private signing keys and local VS Code settings. GitHub Actions is optional for local builds and Garmin submission.

```sh
git status
git diff
git add -A
git diff --cached --stat
git commit -m "Describe the WatchItFlip change"
git push
```

## Implementation

- `manifest.xml` declares a Watch App for `venu3s`, with zero permissions. The watch does the flip entirely offline.
- `source/WatchItFlipApp.mc` handles lifecycle, seeding Garmin's pseudo-random generator, and input dispatch.
- `source/CoinFlip.mc` samples a random bit when a new flip starts and tracks a four-second ease-out independently of redraws.
- `source/WatchItFlipView.mc` renders the coin's changing height, the edge and glint, and the result. After the first animation frame, drawing clears only the coin region. A 40 ms timer runs during the flip and stops on completion or Back. The short result vibration respects the watch's vibration setting.
- `resources/drawables` contains the optimized cartoon faces and launcher icon. The coin is drawn up to 260 px across on the Venu 3S's 390 px screen.
- `resources/fonts` contains the anti-aliased Expletus Sans Bold bitmap fonts for the on-watch labels and Dy signature. Each atlas includes the glyphs its labels use. Regenerate the atlas for the relevant size if a new label needs additional characters. [Font source](https://github.com/googlefonts/Expletus-Sans) · [SIL Open Font License](../resources/fonts/OFL.txt)
- `examples/hello-world` is a separate Watch App with its own manifest and app ID.

## Artwork and limitations

The watch faces are original cartoon interpretations. The design combines a coral flower and hand-lettered 50 SEN on one face with an olive vine on the other. [Bank Negara Malaysia coin reference](https://www.bnm.gov.my/-/currency/coins/50sen) · [BNM reproduction guidelines](https://www.bnm.gov.my/documents/20124/39730/en_reproduction_guide.pdf) · [BNM website image terms](https://www.bnm.gov.my/terms-of-use)

Build and simulator validation used Connect IQ SDK 9.3.0 and Java 21. Physical watch performance, haptics, USB installation, and Garmin Store review require separate checks.
