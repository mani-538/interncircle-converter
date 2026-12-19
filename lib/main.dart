import 'package:flutter/material.dart';

enum ConverterKind { factor, temperature }

class ConverterConfig {
  final String title;
  final IconData icon;
  final ConverterKind kind;
  final List<String> units;
  final Map<String, double>? factorsToBase;

  const ConverterConfig({
    required this.title,
    required this.icon,
    required this.kind,
    required this.units,
    this.factorsToBase,
  });
}

const lengthConfig = ConverterConfig(
  title: 'Length',
  icon: Icons.straighten,
  kind: ConverterKind.factor,
  units: ['m', 'km', 'cm', 'mile'],
  factorsToBase: {'m': 1.0, 'km': 1000.0, 'cm': 0.01, 'mile': 1609.344},
);

const weightConfig = ConverterConfig(
  title: 'Weight',
  icon: Icons.monitor_weight_outlined,
  kind: ConverterKind.factor,
  units: ['kg', 'g', 'lb'],
  factorsToBase: {'kg': 1.0, 'g': 0.001, 'lb': 0.45359237},
);

const temperatureConfig = ConverterConfig(
  title: 'Temperature',
  icon: Icons.thermostat,
  kind: ConverterKind.temperature,
  units: ['C', 'F', 'K'],
);

double convertFactor(
  double value,
  String from,
  String to,
  Map<String, double> factorsToBase,
) {
  final base = value * factorsToBase[from]!;
  return base / factorsToBase[to]!;
}

double convertTemperature(double value, String from, String to) {
  if (from == to) return value;

  final double celsius = switch (from) {
    'C' => value,
    'F' => (value - 32) * 5 / 9,
    'K' => value - 273.15,
    _ => throw ArgumentError('Unsupported unit: $from'),
  };

  return switch (to) {
    'C' => celsius,
    'F' => celsius * 9 / 5 + 32,
    'K' => celsius + 273.15,
    _ => throw ArgumentError('Unsupported unit: $to'),
  };
}

double convertValue(
  double value,
  ConverterConfig config,
  String from,
  String to,
) {
  if (config.kind == ConverterKind.temperature) {
    return convertTemperature(value, from, to);
  }
  return convertFactor(value, from, to, config.factorsToBase!);
}

void runConversionAssertions() {
  assert((convertValue(1, lengthConfig, 'km', 'm') - 1000).abs() < 0.0001);
  assert(
    (convertValue(1, lengthConfig, 'mile', 'm') - 1609.344).abs() < 0.0001,
  );
  assert((convertValue(1, weightConfig, 'kg', 'g') - 1000).abs() < 0.0001);
  assert(
    (convertValue(1, weightConfig, 'lb', 'kg') - 0.45359237).abs() < 0.0001,
  );
  assert((convertValue(100, temperatureConfig, 'C', 'F') - 212).abs() < 0.0001);
  assert(
    (convertValue(0, temperatureConfig, 'C', 'K') - 273.15).abs() < 0.0001,
  );
}

void main() {
  runConversionAssertions();
  runApp(const MaterialApp(home: HomePage()));
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const List<ConverterConfig> converters = [
    lengthConfig,
    weightConfig,
    temperatureConfig,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Converters')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: converters.length,
        itemBuilder: (context, index) {
          final item = converters[index];
          return Card(
            child: ListTile(
              leading: Icon(item.icon),
              title: Text(item.title),
              subtitle: Text('Units: ${item.units.join(', ')}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ConverterPage(config: item),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class ConverterPage extends StatefulWidget {
  final ConverterConfig config;

  const ConverterPage({super.key, required this.config});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final TextEditingController _controller = TextEditingController(text: '1');
  late String _fromUnit;
  late String _toUnit;

  @override
  void initState() {
    super.initState();
    _fromUnit = widget.config.units.first;
    _toUnit = widget.config.units.length > 1
        ? widget.config.units[1]
        : widget.config.units.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _swapUnits() {
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    final raw = _controller.text.trim();
    final parsed = double.tryParse(raw);
    final isValid = raw.isNotEmpty && parsed != null && parsed.isFinite;

    String resultText = 'Enter a valid number to convert';
    if (isValid) {
      final converted = convertValue(parsed, widget.config, _fromUnit, _toUnit);
      resultText = '${converted.toStringAsFixed(4)} $_toUnit';
    }

    return Scaffold(
      appBar: AppBar(title: Text('${widget.config.title} Converter')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Value',
                hintText: 'Enter a number (e.g. 10)',
                errorText: isValid ? null : 'Please enter a valid number',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _fromUnit,
                    decoration: const InputDecoration(labelText: 'From'),
                    items: widget.config.units
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _fromUnit = val);
                    },
                  ),
                ),
                IconButton(
                  onPressed: _swapUnits,
                  tooltip: 'Swap units',
                  icon: const Icon(Icons.swap_horiz),
                ),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _toUnit,
                    decoration: const InputDecoration(labelText: 'To'),
                    items: widget.config.units
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _toUnit = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  resultText,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
