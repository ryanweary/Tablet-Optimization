# Galaxy Tab A11+ Performance Setup

How to get a new Samsung Galaxy Tab A11+ (model SM-X230 / SM-X236) running as fast as it can.
Part A uses only the tablet's own settings. Part B is optional: it uses a computer and a USB cable to remove preinstalled apps.

Menu names below are from One UI 7 (Android 15). If your tablet has a newer update, an item may have moved a little. Use the search bar at the top of Settings to find it.

## Part A: On the tablet (about 20 minutes)

### 1. Install all updates first
A new tablet usually has a large update waiting, and it often improves speed.
- **Settings → Software update → Download and install.** Repeat until nothing new is offered.
- **Play Store → profile icon → Manage apps & device → Update all.**
- **Galaxy Store → Menu → Updates → Update all.**
- Restart when you're done.

### 2. Make the screen feel faster
- **Settings → Display → Motion smoothness → High.** This makes scrolling as smooth as the screen allows, at a small cost in battery.
- **Settings → Accessibility → Visibility enhancements → turn off "Reduce animations"** if you want animations kept but shortened. Step 3 shortens them.

### 3. Shorten animations (makes everything feel snappier)
1. **Settings → About tablet → Software information**, then tap **Build number** 7 times to unlock Developer options.
2. **Settings → Developer options**, then set **Window animation scale**, **Transition animation scale** and **Animator duration scale** to **0.5x**.
   - Avoid "Animation off". It can make some apps look glitchy, and 0.5x feels almost as fast.
   - Leave all other Developer options alone. In particular, leave **"Background process limit"** set to Standard limit, because lowering it makes the tablet slower.

### 4. Memory and background apps
- **Settings → Device care → Memory → RAM Plus.** If your tablet has 8 GB of RAM, turn it **off** and restart; on most devices this makes the system feel more responsive. If it has 4 GB or 6 GB, leave it at the default.
- **Settings → Battery → Background usage limits**: put apps you rarely use into **Sleeping apps** or **Deep sleeping apps**. Don't add messaging or email apps, or you'll miss notifications.
- **Settings → Device care → Auto optimisation**: turn on **Restart when needed**.

### 5. Turn off things you don't use
- **Settings → Apps**: open any preinstalled app you don't want and tap **Uninstall** or **Disable**. Part B does this faster for apps that can't be disabled here.
- **Settings → Advanced features**: turn off features you won't use, such as Bixby Routines and Motions and gestures.
- **Settings → Connections → More connection settings → Nearby device scanning → Off.**
- **Home screen**: swipe right. If you see the Samsung Free or Google Discover feed and don't use it, long-press the home screen, open **Settings**, and turn off the feed page.
- Use a static wallpaper rather than a live one.

### 6. Gaming (optional)
- Open **Game Booster** while a game is running (swipe from the edge to reach it) and set the game performance mode to **Performance**, if your software version offers that option.

### 7. Habits that keep it fast
- Keep at least 10–15% of storage free (**Settings → Device care → Storage**).
- Restart the tablet about once a week.
- Skip "RAM cleaner", "booster" and antivirus apps from the Play Store. They slow the tablet down and Android already handles this itself.

## Part B: Remove preinstalled apps from a computer (optional)

`scripts/optimize.sh` connects to the tablet over USB and does three things:
1. It sets all three animation speeds to 0.5x.
2. It removes the apps listed in [`scripts/packages.txt`](scripts/packages.txt), such as Facebook, Netflix, OneDrive, Bixby, AR apps and Samsung Tips. They are removed for your user only, so nothing is deleted from the system and every app can be restored.
3. It precompiles your installed apps so they open faster.

**Nothing essential is on the list.** Open `packages.txt` before you start and delete any line for an app you want to keep. For example, keep the Netflix line out if you use Netflix and don't want to download it again.

### Setup (once)
1. On the computer, install **Android SDK Platform-Tools** from developer.android.com/tools/releases/platform-tools and make sure `adb` works in a terminal. These scripts need bash, so on Windows run them in WSL or Git Bash.
2. On the tablet, unlock Developer options (Part A, step 3), then turn on **Developer options → USB debugging**.
3. Connect the cable and tap **Allow** on the tablet's prompt.

### Run
```bash
./scripts/optimize.sh          # preview: shows exactly what would change, changes nothing
./scripts/optimize.sh --apply  # make the changes
```
Restart the tablet afterwards. When you're finished, you can turn **USB debugging** back off.

### Undo
```bash
./scripts/restore.sh           # restores removed apps and sets animations back to 1x
```
A factory reset also brings everything back.
