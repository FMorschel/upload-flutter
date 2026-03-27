import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

class DirectoryWatcher extends StatefulWidget {
  const DirectoryWatcher({required this.directoryPath, super.key});

  final String directoryPath;

  @override
  State<DirectoryWatcher> createState() => _DirectoryWatcherState();
}

class _DirectoryWatcherState extends State<DirectoryWatcher> {
  late List<FileSystemEntity> _files;
  StreamSubscription<FileSystemEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    _files = _readDirectory();
    _startWatching();
  }

  @override
  void didUpdateWidget(DirectoryWatcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.directoryPath != widget.directoryPath) {
      _stopWatching();
      _files = _readDirectory();
      _startWatching();
    }
  }

  @override
  void dispose() {
    _stopWatching();
    super.dispose();
  }

  List<FileSystemEntity> _readDirectory() =>
      Directory(widget.directoryPath).listSync().whereType<File>().toList();

  void _startWatching() {
    _subscription = Directory(widget.directoryPath).watch().listen((_) {
      if (mounted) {
        setState(() {
          _files = _readDirectory();
        });
      }
    });
  }

  void _stopWatching() {
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  @override
  Widget build(BuildContext context) {
    if (_files.isEmpty) {
      return const Center(child: Text('No files in directory.'));
    }

    return ListView.builder(
      itemCount: _files.length,
      itemBuilder: (context, index) => ListTile(
        leading: const Icon(Icons.insert_drive_file),
        title: Text(p.basename(_files[index].path)),
      ),
    );
  }
}
