import 'package:flutter_ua/flutter_ua.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'flutter_ua example',
      home: UserAgentPage(),
    );
  }
}

class UserAgentPage extends StatefulWidget {
  const UserAgentPage({super.key});

  @override
  State<UserAgentPage> createState() => _UserAgentPageState();
}

class _UserAgentPageState extends State<UserAgentPage> {
  late Future<UserAgentInfo> _info = FlutterUserAgent.load();

  void _refresh() {
    setState(() {
      _info = FlutterUserAgent.load(refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('flutter_ua example'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _refresh,
          ),
        ],
      ),
      body: FutureBuilder<UserAgentInfo>(
        future: _info,
        builder: (context, snapshot) => switch (snapshot) {
          AsyncSnapshot(:final error?) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Failed to load the user agent:\n$error',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          AsyncSnapshot(:final data?) => UserAgentList(info: data),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class UserAgentList extends StatelessWidget {
  const UserAgentList({required this.info, super.key});

  final UserAgentInfo info;

  @override
  Widget build(BuildContext context) {
    final platform = switch (info.platform) {
      AndroidDetails(:final sdkInt) => 'Android (API $sdkInt)',
      IosDetails(isSimulator: true) => 'iOS Simulator',
      IosDetails() => 'iOS device',
    };

    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.devices),
          title: Text(info.deviceName),
          subtitle: Text(platform),
        ),
        const Divider(),
        for (final MapEntry(:key, :value) in info.toMap().entries)
          ListTile(
            dense: true,
            title: Text(key),
            subtitle: SelectableText('${value ?? '(not available)'}'),
          ),
      ],
    );
  }
}
