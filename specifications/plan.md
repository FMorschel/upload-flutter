# Implementation Plan

**⚠️ CRITICAL REQUIREMENT:** 
After completing **every step** below, you MUST run `dart analyze` and `dart fix --apply`, and guarantee that no diagnostics or warnings are left before moving to the next step.

## Step-by-Step Task List

- [x] **Step 1: Setup Dependencies**
  - Add `shared_preferences`, `shelf`, `shelf_router`, `shelf_multipart`, `network_info_plus`, and `file_picker` to `pubspec.yaml`.
  - Add `path` and `mime` if needed for extension/content-type handling.
  - Run `flutter pub get`.

- [x] **Step 2: Preferences & State Management**
  - Create a service (e.g., `lib/services/preferences_service.dart`) to wrap `SharedPreferences`.
  - Implement methods to getter/setter the `savedDirectory` (String) and `serverPort` (int, default `8080`).

- [x] **Step 3: Network Info Service**
  - Create a utility (e.g., `lib/services/network_service.dart`) using `network_info_plus` to retrieve the device's local IPv4 address.

- [x] **Step 4: HTTP Server Logic**
  - Create `lib/services/server_manager.dart`.
  - Implement a start method that binds `shelf_io.serve` to `InternetAddress.anyIPv4` on the configured port.
  - Add a router with a `POST /upload` endpoint.
  - Use `shelf_multipart` to decode the request, extract the file bytes, and write them to the configured directory.
  - Implement a stop method to close the server cleanly.

- [x] **Step 5: File Watcher Logic**
  - Create a widget or service (e.g., `lib/widgets/directory_watcher.dart`) that takes a directory path.
  - On init, read the directory synchronously using `Directory(path).listSync()`.
  - Listen to `Directory(path).watch()` stream to update the file list dynamically when files are added or removed.

- [x] **Step 6: Build the Main UI**
  - Update `lib/main.dart` to tie everything together.
  - Add a button calling `file_picker` for directory selection.
  - Add a `TextField` (numeric) for port configuration.
  - Add a "Start/Stop Server" toggle button.
  - Display the generated `curl` command using the retrieved IP and configured port once the server is started.
  - Render the `DirectoryWatcher` widget to show the folder's files.

- [x] **Step 7: Final Manual Testing**
  - Select a folder and start the server.
  - Copy the provided `curl` command and run it from a terminal.
  - Verify the upload is successful and appears in the watcher UI immediately.
