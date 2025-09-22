import 'package:flutter/material.dart';
import 'dart:math' as math;

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime? checkInAt;
  DateTime? checkOutAt;
  DateTime? lunchOutAt;
  DateTime? lunchInAt;
  // Stores recent permission requests
  final List<Map<String, dynamic>> _permissions = [];

  final List<Map<String, dynamic>> mockHistory = List.generate(7, (index) {
    final DateTime day = DateTime.now().subtract(Duration(days: index));
    final String dateStr = '${day.day.toString().padLeft(2, '0')}/${day.month.toString().padLeft(2, '0')}/${day.year}';
    final String inStr = '${(8 + math.Random().nextInt(2)).toString().padLeft(2, '0')}:${(10 + math.Random().nextInt(40)).toString().padLeft(2, '0')}';
    final String lunchOutStr = '${(12).toString().padLeft(2, '0')}:${(0 + math.Random().nextInt(20)).toString().padLeft(2, '0')}';
    final String lunchInStr = '${(13).toString().padLeft(2, '0')}:${(0 + math.Random().nextInt(20)).toString().padLeft(2, '0')}';
    final String outStr = '${(17 + math.Random().nextInt(1)).toString().padLeft(2, '0')}:${(0 + math.Random().nextInt(59)).toString().padLeft(2, '0')}';
    final String status = ['A tiempo', 'Tarde', 'Permiso'][math.Random().nextInt(3)];
    return {
      'date': dateStr,
      'in': inStr,
      'lunchOut': lunchOutStr,
      'lunchIn': lunchInStr,
      'out': outStr,
      'status': status,
    };
  });

  void _checkIn() {
    setState(() {
      checkInAt = DateTime.now();
      lunchOutAt = null;
      lunchInAt = null;
      checkOutAt = null;
    });
  }

  void _lunchOut() {
    setState(() {
      lunchOutAt = DateTime.now();
    });
  }

  void _lunchIn() {
    setState(() {
      lunchInAt = DateTime.now();
    });
  }

  void _checkOut() {
    setState(() {
      checkOutAt = DateTime.now();
    });
  }

  Future<void> _requestPermission() async {
    final TextEditingController reasonController = TextEditingController();
    final String? reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Solicitar permiso'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Motivo (opcional)',
            hintText: 'Ej: Cita médica, asunto personal, etc.',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(reasonController.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (reason != null) {
      final DateTime now = DateTime.now();
      final String dateStr = '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
      setState(() {
        _permissions.insert(0, {
          'date': dateStr,
          'time': '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
          'reason': reason.isEmpty ? null : reason,
        });
        mockHistory.insert(0, {
          'date': dateStr,
          'in': '--:--',
          'lunchOut': '--:--',
          'lunchIn': '--:--',
          'out': '--:--',
          'status': 'Permiso',
          'reason': reason.isEmpty ? null : reason,
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool canCheckIn = checkInAt == null;
    final bool canLunchOut = checkInAt != null && lunchOutAt == null;
    final bool canLunchIn = lunchOutAt != null && lunchInAt == null;
    final bool canCheckOut = lunchInAt != null && checkOutAt == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de Asistencia'),
        actions: [
          IconButton(
            tooltip: 'Salir',
            onPressed: () => Navigator.of(context).pushReplacementNamed('/'),
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final bool isNarrow = constraints.maxWidth < 360;
                return GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isNarrow ? 1 : 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: isNarrow ? 2.0 : 2.4,
                  ),
                  children: [
                    _SummaryCard(
                      title: 'Entrada',
                      value: checkInAt == null
                          ? '--:--'
                          : '${checkInAt!.hour.toString().padLeft(2, '0')}:${checkInAt!.minute.toString().padLeft(2, '0')}',
                      color: colors.primary,
                      icon: Icons.login_rounded,
                    ),
                    _SummaryCard(
                      title: 'Salida almuerzo',
                      value: lunchOutAt == null
                          ? '--:--'
                          : '${lunchOutAt!.hour.toString().padLeft(2, '0')}:${lunchOutAt!.minute.toString().padLeft(2, '0')}',
                      color: Colors.orange,
                      icon: Icons.restaurant_menu,
                    ),
                    _SummaryCard(
                      title: 'Entrada almuerzo',
                      value: lunchInAt == null
                          ? '--:--'
                          : '${lunchInAt!.hour.toString().padLeft(2, '0')}:${lunchInAt!.minute.toString().padLeft(2, '0')}',
                      color: Colors.teal,
                      icon: Icons.replay_circle_filled,
                    ),
                    _SummaryCard(
                      title: 'Salida trabajo',
                      value: checkOutAt == null
                          ? '--:--'
                          : '${checkOutAt!.hour.toString().padLeft(2, '0')}:${checkOutAt!.minute.toString().padLeft(2, '0')}',
                      color: colors.tertiary,
                      icon: Icons.logout_rounded,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.badge_outlined, color: colors.primary),
                        const SizedBox(width: 8),
                        Text('Guardado', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: colors.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            canCheckOut
                                ? 'En jornada'
                                : canCheckIn
                                    ? 'Disponible'
                                    : 'Finalizado',
                            style: TextStyle(color: colors.primary, fontWeight: FontWeight.w700),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final bool isNarrow = constraints.maxWidth < 360;
                        if (isNarrow) {
                          return Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: canCheckIn ? _checkIn : null,
                                  icon: const Icon(Icons.play_circle_fill_rounded),
                                  label: const Text('Registrar Entrada'),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: canLunchOut ? _lunchOut : null,
                                  icon: const Icon(Icons.restaurant_menu),
                                  label: const Text('SA ALM'),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: canLunchIn ? _lunchIn : null,
                                  icon: const Icon(Icons.replay_circle_filled),
                                  label: const Text('EN ALM'),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: canCheckOut ? _checkOut : null,
                                  icon: const Icon(Icons.stop_circle_outlined),
                                  label: const Text('Sa. Trabajo'),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _requestPermission,
                                  icon: const Icon(Icons.event_busy),
                                  label: const Text('Permiso'),
                                ),
                              ),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: canCheckIn ? _checkIn : null,
                                    icon: const Icon(Icons.play_circle_fill_rounded),
                                    label: const Text('Registrar Entrada'),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: canLunchOut ? _lunchOut : null,
                                    icon: const Icon(Icons.restaurant_menu),
                                    label: const Text('Sa. Almuerzo'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: canLunchIn ? _lunchIn : null,
                                    icon: const Icon(Icons.replay_circle_filled),
                                    label: const Text('En. Almuerzo'),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: canCheckOut ? _checkOut : null,
                                    icon: const Icon(Icons.stop_circle_outlined),
                                    label: const Text('Salida Trabajo'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _requestPermission,
                                    icon: const Icon(Icons.event_busy),
                                    label: const Text('Permiso'),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(child: SizedBox.shrink()),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Historial reciente', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: mockHistory.length,
                separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
                itemBuilder: (context, index) {
                  final item = mockHistory[index];
                  final String status = item['status'];
                  final Color badgeColor = status == 'A tiempo'
                      ? Colors.green
                      : status == 'Tarde'
                          ? Colors.orange
                          : Colors.blueGrey;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: badgeColor.withOpacity(0.12),
                      child: Icon(Icons.calendar_today, color: badgeColor),
                    ),
                    title: Text(item['date'], style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Builder(
                      builder: (_) {
                        final String base = 'In: ${item['in']}  •  Lunch out: ${item['lunchOut']}  •  Lunch in: ${item['lunchIn']}  •  Out: ${item['out']}';
                        final String? reason = item['reason'] as String?;
                        if (item['status'] == 'Permiso' && (reason != null && reason.isNotEmpty)) {
                          return Text('$base  •  Motivo: $reason');
                        }
                        return Text(base);
                      },
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: badgeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(status, style: TextStyle(color: badgeColor, fontWeight: FontWeight.w700)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
                    const SizedBox(height: 3),
                    Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}


