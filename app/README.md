# Converter Tools - Desktop Application

A modern, cross-platform desktop application built with Flutter for converting videos, audio, PDFs, and compressing files.

## Features

- **Video Downloader** - Download videos and audio from YouTube and other platforms
- **Video to MP3** - Extract audio from video files with custom bitrate selection
- **Video Converter** - Convert between multiple formats (MP4, WebM, AVI, MOV, MKV, FLV)
- **PDF Converter** - Bidirectional conversion between PDF and Word documents
- **File Compressor** - Compress images, videos, and documents with multiple compression levels

## Supported Platforms

- Windows 10+
- macOS 10.14+
- Linux (Ubuntu, Fedora, Debian)

## Requirements

Before you begin, ensure you have the following installed:

### 1. Flutter SDK
Download from [https://flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install)

After installation, verify:
```bash
flutter --version
dart --version
```

### 2. Platform-Specific Requirements

#### Windows
- Windows 10 or later
- Visual Studio 2022 or Visual C++ Build Tools

#### macOS
- macOS 10.14 or later
- Xcode 13.0 or later

#### Linux
```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev build-essential
```

### 3. System Dependencies for Conversion

The app requires FFmpeg for video/audio processing and additional libraries for PDF conversion.

#### Windows
```bash
# Install ffmpeg via chocolatey or download from https://ffmpeg.org/download.html
choco install ffmpeg
```

#### macOS
```bash
brew install ffmpeg
```

#### Linux
```bash
sudo apt-get install ffmpeg
# For PDF conversion
sudo apt-get install libreoffice
```

## Installation & Setup

1. **Clone or extract the project**
```bash
cd flutter_converter_app
```

2. **Get Flutter dependencies**
```bash
flutter pub get
```

3. **Run the application**

For Windows:
```bash
flutter run -d windows
```

For macOS:
```bash
flutter run -d macos
```

For Linux:
```bash
flutter run -d linux
```

## Building for Release

### Windows
```bash
flutter build windows --release
# Output: build/windows/runner/Release/converter_tools.exe
```

### macOS
```bash
flutter build macos --release
# Output: build/macos/Build/Products/Release/converter_tools.app
```

### Linux
```bash
flutter build linux --release
# Output: build/linux/x64/release/bundle/
```

## Project Structure

```
flutter_converter_app/
├── lib/
│   ├── main.dart                      # App entry point
│   ├── screens/
│   │   ├── home_screen.dart           # Main home page
│   │   ├── video_downloader_screen.dart
│   │   ├── video_to_mp3_screen.dart
│   │   ├── video_converter_screen.dart
│   │   ├── pdf_converter_screen.dart
│   │   └── file_compressor_screen.dart
│   └── widgets/
│       └── tool_card.dart             # Reusable tool card widget
├── pubspec.yaml                       # Dependencies
└── README.md
```

## Dependencies

- **google_fonts** - Custom typography
- **file_picker** - File selection dialog
- **ffmpeg_kit_flutter** - Video/audio conversion
- **pdf** - PDF manipulation
- **image** - Image compression
- **provider** - State management

## Configuration

### FFmpeg Integration

The app uses `ffmpeg_kit_flutter` for media processing. Ensure FFmpeg is installed on your system and accessible from PATH.

### File Storage

All converted files are saved to:
- **Windows**: `C:\Users\[YourUser]\Downloads`
- **macOS**: `~/Downloads`
- **Linux**: `~/Downloads`

## Usage

1. **Select a tool** from the home screen
2. **Upload your file** using the file picker
3. **Configure settings** (quality, format, compression level)
4. **Start conversion** and monitor progress
5. **Download** the converted file from your Downloads folder

## Troubleshooting

### Flutter not found
Make sure Flutter is in your PATH:
```bash
# Add to ~/.bashrc or ~/.zshrc
export PATH="$PATH:/path/to/flutter/bin"
```

### FFmpeg not found
Ensure FFmpeg is installed and in your PATH. On Windows, add FFmpeg bin folder to PATH.

### Permission errors on Linux
Grant execute permission to the binary:
```bash
chmod +x build/linux/x64/release/bundle/converter_tools
```

### File picker not working
Update file_picker plugin:
```bash
flutter pub upgrade file_picker
```

## Performance Tips

- For large video files, use Medium compression level
- Close other applications to improve conversion speed
- On Linux, ensure sufficient disk space for temporary conversion files

## License

This project is open source and available under the MIT License.

## Support

For issues or feature requests, please submit them through the project's issue tracker.

## Development

### Run in debug mode
```bash
flutter run -d <platform> --debug
```

### Run with verbose logging
```bash
flutter run -v
```

### Hot reload during development
Press `r` in the terminal while running to hot reload changes.

## Building Custom Installers

### Windows (MSI Installer)
Requires MSIX packaging tools. See: [Windows App Packaging](https://pub.dev/packages/msix)

### macOS (DMG)
Create a DMG using:
```bash
hdiutil create -volname converter_tools -srcfolder build/macos/Build/Products/Release/ -ov -format UDZO converter_tools.dmg
```

### Linux (AppImage)
Use AppImage builder or create a .deb package.

---

**Last Updated**: February 2026
**Flutter Version**: 3.0+
