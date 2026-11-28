# AppData DPI — one-shot build

Target: iPhone arm64e / iOS 16.x / Dopamine RootHide.

This project builds one RootHide package containing a per-Bundle-ID DPI runtime and a Preferences pane. The original AppData 2.7.5 package is included as the reference input.

Build on GitHub Actions: macos-26 + Theos + iPhoneOS SDK. The output is `AppData-DPI-roothide.deb`.

DPI values: Mặc định, 80%, 90%, 100%, 110%, 120%, 130%, 150%, Tùy chỉnh (50–200%).
