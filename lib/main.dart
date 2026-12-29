import 'package:flutter/material.dart';

void main() => runApp(const GFTrackerApp());

const lavender = Color(0xFFF1F0FA);
const ink = Color(0xFF30334B);
const sage = Color(0xFFE5EFEB);
const lilac = Color(0xFFE8E1F3);

class GFTrackerApp extends StatelessWidget {
  const GFTrackerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'GF Tracker',
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: lavender,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7775A6)),
      fontFamily: 'Roboto',
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: .76),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: Colors.white.withValues(alpha: .8))),
      ),
    ),
    home: const DashboardPage(),
  );
}

class TrackerDevice {
  TrackerDevice({required this.name, required this.phone, this.interval = 'Manual only'});
  final String name;
  final String phone;
  String interval;
  bool tracking = false;
  String lastLocation = 'No location received';
}

const intervalOptions = [
  'Manual only', '1 minute', '5 minutes', '20 minutes', '30 minutes',
  '1 hour', '2 hours', '5 hours', '24 hours'
];

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final devices = <TrackerDevice>[];
  int selected = 0;

  Future<void> _addDevice() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Add tracker'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Device name')),
        TextField(controller: phone, keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Tracker SIM phone number')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
      ],
    ));
    if (ok == true && name.text.trim().isNotEmpty && phone.text.trim().isNotEmpty &&
        !devices.any((d) => d.phone == phone.text.trim())) {
      setState(() => devices.add(TrackerDevice(name: name.text.trim(), phone: phone.text.trim())));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: lavender, title: const Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text('GF Tracker', style: TextStyle(color: ink, fontWeight: FontWeight.w800)),
          Text('Your locations, in one place', style: TextStyle(fontSize: 12, color: Colors.black54))]),
      actions: [IconButton(onPressed: _addDevice, icon: const Icon(Icons.add_circle_outline))],
    ),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      _glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Your devices', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ink)),
          Text('${devices.length} registered', style: const TextStyle(color: Colors.black54)),
        ]),
        const SizedBox(height: 12),
        if (devices.isEmpty)
          const Padding(padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: Text('Add your first GF-07 tracker.')))
        else ...devices.asMap().entries.map((entry) {
          final i = entry.key; final d = entry.value;
          return ListTile(
            selected: selected == i,
            selectedTileColor: lavender,
            leading: CircleAvatar(backgroundColor: i.isEven ? sage : lilac,
              child: const Icon(Icons.location_on_outlined, color: ink)),
            title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${d.phone}\n${d.tracking ? "Tracking enabled" : "Tracking paused"}'),
            isThreeLine: true,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => setState(() => selected = i),
          );
        }),
      ])),
      const SizedBox(height: 14),
      _glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Tracking controls', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ink)),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: intervalOptions.first,
          decoration: const InputDecoration(labelText: 'Request interval'),
          items: intervalOptions.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: devices.isEmpty ? null : (v) => setState(() => devices[selected].interval = v ?? intervalOptions.first),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: devices.isEmpty ? null : () => _showSmsNotWired(),
          icon: const Icon(Icons.sms_outlined), label: const Text('Request location (SMS 777)'),
        ),
        OutlinedButton(
          onPressed: devices.isEmpty ? null : () => _showSmsNotWired(),
          child: const Text('Start / update automatic tracking'),
        ),
        TextButton(
          onPressed: devices.isEmpty ? null : () => setState(() => devices[selected].tracking = false),
          child: const Text('Stop automatic tracking'),
        ),
      ])),
      const SizedBox(height: 14),
      _glassCard(child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline, color: Color(0xFF9B793D)),
        SizedBox(width: 10),
        Expanded(child: Text('Location estimates may be inaccurate. GPS/LBS source is not verified.',
          style: TextStyle(color: Color(0xFF806536)))),
      ])),
      const SizedBox(height: 18),
      const Center(child: Text('SMS, local database and map integration are the next implementation stage.',
        style: TextStyle(color: Colors.black54, fontSize: 12))),
    ]),
  );

  Widget _glassCard({required Widget child}) => Card(
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );

  void _showSmsNotWired() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('SMS platform-channel integration is not wired in this starter yet.'),
    ));
  }
}
