# Product Requirements Document (PRD)

## Project Overview
The "Flutter Upload Server App" is a Flutter application that allows a host computer to act as an ad-hoc file upload server. Users on the same local network can push files securely into a designated path on the host device.

## Core Features
1. **Folder Selection:**
   - Native OS directory selection dialog (via `file_picker`).
   - Validates that the selected path exists before allowing the server to start.

2. **Port Configuration & Persistence:**
   - Editable server port field (defaults to `8080`).
   - Saves the selected folder path and port across app restarts using `shared_preferences`.

3. **Ad-Hoc HTTP Server:**
   - Serves an endpoint (`POST /upload`) using `shelf`, `shelf_router`, and `shelf_multipart`.
   - Binds to `InternetAddress.anyIPv4` so it can be reached via the local network.
   - Parses incoming multipart form data and saves the files directly to the selected directory.

4. **Dynamic Connection Instructions:**
   - Automatically retrieves the local IPv4 address (via `network_info_plus`).
   - Displays a copyable, hardcoded terminal command mimicking: 
     `curl -F "file=@/path/to/my_file.txt" http://<local_ip>:<configured_port>/upload`

5. **Real-time Folder Watcher View:**
   - Visually displays the contents of the chosen directory.
   - Watches for file system events (`Directory.watch()`).
   - Updates the UI instantaneously when a new file is uploaded.

## Technical Stack
- **Framework:** Flutter
- **Packages:**
  - `shared_preferences`: Persistent settings.
  - `shelf`, `shelf_router`, `shelf_multipart`: HTTP Server and request parsing.
  - `network_info_plus`: Local IP resolution.
  - `file_picker`: Native directory selection.
  - `path`: Path manipulation utilities.
