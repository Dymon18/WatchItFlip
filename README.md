# WatchItFlip

A four-second coin flip for the French Grey Garmin Venu 3S. The round AMOLED screen frames two gold cartoon faces. The coral hibiscus with **50 SEN** is heads, and the curling vine is tails. Tap the coin or press the upper-right button to flip. The result stays on screen in pastel orange for **HEADS** or pastel blue for **TAILS**. The soft grey **Dy** signature stays in place throughout the animation.

<p>
  <img src="docs/preview.png" width="780" alt="WatchItFlip Venu 3S simulator screens showing the starting hibiscus coin, a mid-flip frame, and the pastel orange heads and pastel blue tails results">
</p>

## Run it from VS Code

1. Clone the repository and open it in VS Code.

   ```sh
   git clone https://github.com/Dymon18/WatchItFlip.git
   cd WatchItFlip
   code .
   ```

   If the `code` command is unavailable, use **File → Open Folder** in VS Code.

2. Install Java 11 or newer, the Connect IQ SDK and **Venu 3S** profile in Garmin's SDK Manager, and the **Monkey C** extension by Garmin. Run **Monkey C: Verify Installation**, then **Monkey C: Generate a Developer Key**. Keep that key in a private folder outside the clone. [Garmin SDK](https://developer.garmin.com/connect-iq/sdk/) · [Monkey C extension](https://marketplace.visualstudio.com/items?itemName=garmin.monkey-c)
3. Open `examples/hello-world` as its own VS Code folder, open `source/HelloWorldApp.mc`, and choose **Run → Run Without Debugging → Venu 3S**. The simulator should display **Hello, Venu 3S!**
4. Reopen the repository root and run `source/WatchItFlipApp.mc` the same way. Try a tap, the upper-right button, and Back. GitHub Actions is optional for this workflow.

## Install on your watch

- **USB from a Mac.** Run **Monkey C: Build for Device → Venu 3S** and choose a release build. Plug in the original Garmin USB-C data and charging cable, quit Garmin Express, and open OpenMTP. Copy `WatchItFlip.prg` into `GARMIN/APPS`, disconnect, and open WatchItFlip from the watch's app list. [Garmin sideloading guide](https://developer.garmin.com/connect-iq/connect-iq-basics/your-first-app/) · [OpenMTP](https://openmtp.ganeshrvel.com/)
- **Connect IQ Store.** Run **Monkey C: Export Project** to produce an `.iq` package. Submit it through Garmin's developer portal with your listing details for review. Once approved and published, the listing is installable through the Connect IQ Store. [Garmin submission guide](https://developer.garmin.com/connect-iq/submit-an-app/)

See [Development](docs/DEVELOPMENT.md) for the detailed setup, signing, simulator checks, Mac USB troubleshooting, store submission, and Git workflow.

## Artwork

The two faces are original cartoon illustrations generated for this project and resized to 210 × 210 px for the watch. The hibiscus, vine, and 50 SEN lettering take broad inspiration from Malaysia's third-series 50 sen coin. The supplied stock image and Bank Negara Malaysia photography are used as visual references only. Bank Negara Malaysia's reproduction guidelines and any separate image rights apply when using actual currency imagery or a close reproduction. [Official coin reference](https://www.bnm.gov.my/-/currency/coins/50sen) · [BNM reproduction guidelines](https://www.bnm.gov.my/documents/20124/39730/en_reproduction_guide.pdf)
