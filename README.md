## Proxy Audio Device

> **Note:** This is a fork of [briankendall/proxy-audio-device](https://github.com/briankendall/proxy-audio-device). It replaces the old settings window with a menu bar agent and adds an opt-in **Launch at login** toggle. This fork publishes no releases or package-manager builds, so install it from source as described below. For the unmodified upstream driver, see the upstream repository.

A macOS HAL audio driver that provides the **Proxy Audio Device** and sends its audio to an **Output Device**. Its purpose is to make macOS system volume controls — the menu bar volume icon and volume keys — work with external audio interfaces that do not allow volume control themselves.

### Installation

Build both products from source as follows.

1. Clone this repository and build the `ProxyAudioDevice` target (the driver) and the `Proxy Audio Device Settings` target (the menu bar agent), as described in [Building](#building).

2. Create the `HAL` directory if it does not exist. Open a terminal window, execute the following command and enter your administrator password when prompted:

        sudo mkdir /Library/Audio/Plug-Ins/HAL

3. Move `ProxyAudioDevice.driver` into `/Library/Audio/Plug-Ins/HAL` and assign it the correct owner. Execute in the directory containing the built driver:

        sudo mv ./ProxyAudioDevice.driver /Library/Audio/Plug-Ins/HAL/
        sudo chown -R root:wheel /Library/Audio/Plug-Ins/HAL/ProxyAudioDevice.driver

4. Either reboot your system or restart Core Audio:

        # macOS <= 13
        sudo launchctl kickstart -k system/com.apple.audio.coreaudiod

        # macOS >= 14.4
        sudo killall coreaudiod

5. Copy `Proxy Audio Device Settings.app` to `/Applications` (or run it from Xcode's build directory) and configure the driver as described below.

### Using the settings agent

After launch, a speaker-shaped icon appears in the menu bar. There is no Dock icon and no application menu bar.

- Left-click the icon to open the popover; click outside it to dismiss it. Closing the popover does not quit the app.
- Right-click the icon for **Settings** and **Quit**.
- Launching the app again from Finder or Spotlight presents the popover.

The popover contains the audio settings, which are stored by the driver. The app registers as the **Configurator** when it needs to read or change them:

- The **Proxy Audio Device** name, for identifying it in system audio preferences.
- The **Output Device** that the Proxy Audio Device sends audio to.
- The buffer size. Smaller values reduce latency but can cause pops and crackles.
- The **Active Condition**: when the Output Device is active (least CPU and battery use, but audio can occasionally be cut off as it starts), while the user is active (more CPU and battery use, but audio is cut off only if playback starts while the system is idle), or always (most CPU and battery use and no system sleep, but audio is never cut off).
- Whether to hide the Proxy Audio Device while the Output Device is unavailable.

**Launch at login** is a toggle in the popover and is not one of the driver's stored settings. It starts off on a fresh install. On macOS 13 and later it registers the app's own login item with `SMAppService.mainAppService`; on macOS 10.11 through 12 it writes a per-user LaunchAgent plist. The checkbox always reflects the active mechanism, so turning it off removes that mechanism again. See [the launch-at-login ADR](docs/adr/0001-launch-at-login.md) for the decision and its consequences.

### Building

Clone this repository and open `proxyAudioDevice.xcodeproj` in Xcode. Build the `ProxyAudioDevice` target for the driver and the `Proxy Audio Device Settings` target for the agent; both are macOS 10.11 compatible. For a local ad-hoc build without a signing team:

    xcodebuild build -project proxyAudioDevice.xcodeproj -target ProxyAudioDevice -configuration Release CODE_SIGNING_ALLOWED=NO
    xcodebuild build -project proxyAudioDevice.xcodeproj -target 'Proxy Audio Device Settings' -configuration Release CODE_SIGNING_ALLOWED=NO

The products land in Xcode's derived data directory, under `~/Library/Developer/Xcode/DerivedData/<project>-*/Build/Products/Release/`. See `GLOSSARY.md` and `docs/adr/` for the project's vocabulary and design decisions.

### Uninstallation

1. If **Launch at login** is on, turn it off in the popover first so the login item is unregistered. Then quit the settings agent by right-clicking its menu bar icon and choosing **Quit**.

2. Open a terminal window and execute:

        sudo rm -rf /Library/Audio/Plug-Ins/HAL/ProxyAudioDevice.driver

3. Either reboot your system or restart Core Audio:

        # macOS <= 13
        sudo launchctl kickstart -k system/com.apple.audio.coreaudiod

        # macOS >= 14.4
        sudo killall coreaudiod

4. If you enabled "Launch at login" on macOS 10.11–12, remove the legacy LaunchAgent so no orphaned entry remains. On macOS 13 and later the app removes it automatically when it launches, and the toggle normally removes it when switched off:

        rm -f ~/Library/LaunchAgents/net.briankendall.Proxy-Audio-Device-Settings.LaunchAtLogin.plist

### Issues

If you make the audio buffer too small then the driver will introduce pops, crackles, or distortion. If you notice that then try increasing the buffer size.

### Possible Future Work

- Indicator in the settings app for when the Proxy Audio Device overruns its buffer and causes audio artifacts
- Proxying more than two channels of audio
- Support for more than one Proxy Audio Device
