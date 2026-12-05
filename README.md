# Termux Desktop GUI – Updated 2026 🖥

Transform your Android smartphone into a Linux Desktop Environment using Termux!

This project provides an automated `install.sh` installation script to help users set up a Linux Desktop GUI on Android devices through Termux. After the first update, an animated mascot assistant (TERMUXAI) guides the rest of the setup with big touch buttons.

## ✨ Features

- Automated installation using `install.sh`
- Linux Desktop Environment setup
- XFCE Desktop GUI (LXQt, MATE and Openbox are experimental)
- PC-like desktop experience on Android
- Easy installation process, guided by a mascot
- Touch-friendly home screen: Desktop, Files, Packages, Terminal, Settings
- Designed for Android devices running Termux
- Termux:X11 support
- VNC desktop support

## 📋 Requirements

- Android device
- Termux
- Internet connection
- Sufficient free storage (about 3 to 4 GB)
- Basic terminal knowledge

## 📥 Downloads

1. Termux: https://github.com/termux/termux-app/releases
2. Termux:X11: https://github.com/termux/termux-x11/releases/tag/nightly
3. Project Repository: https://github.com/susher6622/Termux-Desktop

## 🚀 Installation for Termux

### ⚡ One-Click Install (tap the copy icon, paste in Termux)

```bash
pkg update -y && pkg install curl -y && curl -fsSL https://raw.githubusercontent.com/susher6622/Termux-Desktop/main/install.sh | bash
```

### Or install with git

```bash
pkg update -y && pkg install git -y && rm -rf Termux-Desktop && git clone https://github.com/susher6622/Termux-Desktop.git && cd Termux-Desktop && bash install.sh
```

### After installation

Open the launcher any time with:

```bash
desktop
```

## 🖥 Termux:X11 Setup

1. Install the Termux app.
2. Install the Termux:X11 APK.
3. Open Termux.
4. Run the installation command above.
5. Follow the mascot's instructions (choose a desktop, wait for the install).
6. Open Termux:X11 when the desktop environment is ready.

> **Note:** Termux:X11 APK and Termux packages must be installed separately. Follow the installation instructions provided by the installer.

## ⚠ Disclaimer

This project is created for educational purposes and Linux learning. Installation results may vary depending on your Android device and Termux environment.

The developer is not responsible for any issues caused by improper installation or modifications.

## 👨💻 Developer

**AX SECURITY**

Cyber Security | Termux | Linux | Technology

⭐ If you find this project useful, consider giving this repository a Star!

## 📜 License

This project is licensed under the MIT License.

See the `LICENSE` file for details.
