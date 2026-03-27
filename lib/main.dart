import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'services/network_service.dart';
import 'services/preferences_service.dart';
import 'services/server_manager.dart';
import 'widgets/directory_watcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var prefs = await PreferencesService.create();
  runApp(MainApp(prefs: prefs));
}

class MainApp extends StatefulWidget {
  const MainApp({required this.prefs, super.key});

  final PreferencesService prefs;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Upload Server',
    themeMode: _themeMode,
    theme: ThemeData.light(useMaterial3: true),
    darkTheme: ThemeData.dark(useMaterial3: true),
    home: UploadHomePage(
      prefs: widget.prefs,
      themeMode: _themeMode,
      onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
    ),
  );
}

class UploadHomePage extends StatefulWidget {
  const UploadHomePage({
    required this.prefs,
    required this.themeMode,
    required this.onThemeModeChanged,
    super.key,
  });

  final PreferencesService prefs;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<UploadHomePage> createState() => _UploadHomePageState();
}

class _UploadHomePageState extends State<UploadHomePage> {
  late TextEditingController _portController;
  late TextEditingController _cmdController;
  final _serverManager = ServerManager();
  final _networkService = NetworkService();

  String? _directory;
  bool _isRunning = false;
  String? _serverIp;
  int? _serverPort;
  int _cmdTab = 0;

  @override
  void initState() {
    super.initState();
    _directory = widget.prefs.savedDirectory;
    _portController = TextEditingController(
      text: widget.prefs.serverPort.toString(),
    );
    _cmdController = TextEditingController();
  }

  @override
  void dispose() {
    _portController.dispose();
    _cmdController.dispose();
    super.dispose();
  }

  Future<void> _pickDirectory() async {
    var path = await FilePicker.platform.getDirectoryPath();
    if (path != null) {
      await widget.prefs.setSavedDirectory(path);
      setState(() => _directory = path);
    }
  }

  Future<void> _toggleServer() async {
    if (_isRunning) {
      await _serverManager.stop();
      setState(() {
        _isRunning = false;
        _serverIp = null;
        _serverPort = null;
      });
      return;
    }

    var dir = _directory;
    if (dir == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a directory first.')),
      );
      return;
    }

    var port =
        int.tryParse(_portController.text) ?? PreferencesService.defaultPort;
    await widget.prefs.setServerPort(port);
    await _serverManager.start(dir, port);

    var ip = await _networkService.getLocalIpAddress() ?? '127.0.0.1';
    setState(() {
      _isRunning = true;
      _serverIp = ip;
      _serverPort = port;
    });
    _cmdController.text = _commandFor(_cmdTab);
  }

  String _commandFor(int tab) {
    var ip = _serverIp!;
    var port = _serverPort!;
    return switch (tab) {
      1 => 'curl.exe http://$ip:$port/upload -F "file=@C:\\path\\to\\file"',
      2 =>
        'Invoke-WebRequest -Uri "http://$ip:$port/upload" '
            r"-Method Post -Form @{file=Get-Item 'C:\path\to\file'}",
      _ => 'curl http://$ip:$port/upload -F "file=@/path/to/file"',
    };
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Upload Server'),
      actions: [
        SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(
              value: ThemeMode.system,
              icon: Icon(Icons.brightness_auto),
            ),
            ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode)),
            ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode)),
          ],
          selected: {widget.themeMode},
          onSelectionChanged: (s) => widget.onThemeModeChanged(s.first),
          showSelectedIcon: false,
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _directory ?? 'No directory selected',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _isRunning ? null : _pickDirectory,
                child: const Text('Select Folder'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _portController,
            enabled: !_isRunning,
            decoration: const InputDecoration(
              labelText: 'Port',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _toggleServer,
            child: Text(_isRunning ? 'Stop Server' : 'Start Server'),
          ),
          if (_serverIp != null) ...[
            const SizedBox(height: 12),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Linux / macOS')),
                ButtonSegment(value: 1, label: Text('Windows')),
                ButtonSegment(value: 2, label: Text('PowerShell')),
              ],
              selected: {_cmdTab},
              onSelectionChanged: (s) => setState(() {
                _cmdTab = s.first;
                _cmdController.text = _commandFor(_cmdTab);
              }),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _cmdController,
                      style: const TextStyle(fontFamily: 'monospace'),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    tooltip: 'Copy',
                    onPressed: () => Clipboard.setData(
                      ClipboardData(text: _cmdController.text),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (_directory != null)
            Expanded(child: DirectoryWatcher(directoryPath: _directory!)),
        ],
      ),
    ),
  );
}
