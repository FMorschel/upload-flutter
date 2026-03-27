# Upload Server

A Flutter desktop app that spins up a local HTTP server to receive file uploads from other devices on the same network.

## What it does

- Lets you pick a local folder as the upload destination
- Starts an HTTP server on a configurable port (default: 8080)
- Displays the ready-to-use upload command for Linux/macOS, Windows, and PowerShell 7+
- Watches the destination folder and lists uploaded files in real time
- Supports light, dark, and system theme modes

## Usage

1. Select a destination folder
2. Set the port if needed (default: 8080)
3. Click **Start Server**
4. Copy the generated command, replace `filename.ext` with your file, and run it from a terminal on any device on the same network

## Requirements

- Flutter 3.x (desktop target: Windows, macOS, Linux)
- The sending device needs `curl` (Linux/macOS/Windows 10+) or PowerShell 7+

## License

MIT — see [LICENSE](LICENSE)
