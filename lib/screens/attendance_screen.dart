import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:app_asistencia/services/attendance_service.dart';
import 'package:app_asistencia/services/token_service.dart';
import 'package:app_asistencia/models/today_attendance.dart';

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
  
  // Loading states for each button
  bool _isCheckingIn = false;
  bool _isLunchOut = false;
  bool _isLunchIn = false;
  bool _isCheckingOut = false;
  
  // Asistencias del día
  TodayAttendanceResponse? _todayAttendance;
  bool _isLoadingTodayAttendance = false;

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

  @override
  void initState() {
    super.initState();
    _loadTodayAttendance();
  }

  /// Carga las asistencias del día actual
  Future<void> _loadTodayAttendance() async {
    setState(() {
      _isLoadingTodayAttendance = true;
    });

    try {
      final response = await AttendanceService.obtenerAsistenciasHoy();
      
      if (mounted) {
        setState(() {
          _todayAttendance = response;
          _isLoadingTodayAttendance = false;
        });

        if (response.success) {
          print('✅ Asistencias del día cargadas: ${response.asistencias.length} registros');
          for (final asistencia in response.asistencias) {
            print('📋 Asistencia: ${asistencia.tipo} - ${asistencia.hora}');
          }
        } else {
          print('⚠️ Error cargando asistencias: ${response.message}');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingTodayAttendance = false;
        });
      }
      print('❌ Error cargando asistencias del día: $e');
    }
  }


  Future<void> _checkIn() async {
    if (_isCheckingIn) return;
    
    setState(() {
      _isCheckingIn = true;
    });

    try {
      final response = await AttendanceService.marcarAsistencia(
        tipo: AttendanceService.entrada,
      );

      if (response.success) {
        // Recargar asistencias del día para actualizar la UI
        await _loadTodayAttendance();
        _showSuccessMessage(response.message);
      } else {
        _showErrorMessage(response.error ?? 'Error al marcar entrada');
      }
    } catch (e) {
      _showErrorMessage('Error inesperado: $e');
    } finally {
      setState(() {
        _isCheckingIn = false;
      });
    }
  }

  Future<void> _lunchOut() async {
    if (_isLunchOut) return;
    
    setState(() {
      _isLunchOut = true;
    });

    try {
      final response = await AttendanceService.marcarAsistencia(
        tipo: AttendanceService.salidaAlmuerzo,
      );

      if (response.success) {
        // Recargar asistencias del día para actualizar la UI
        await _loadTodayAttendance();
        _showSuccessMessage(response.message);
      } else {
        _showErrorMessage(response.error ?? 'Error al marcar salida a almuerzo');
      }
    } catch (e) {
      _showErrorMessage('Error inesperado: $e');
    } finally {
      setState(() {
        _isLunchOut = false;
      });
    }
  }

  Future<void> _lunchIn() async {
    if (_isLunchIn) return;
    
    setState(() {
      _isLunchIn = true;
    });

    try {
      final response = await AttendanceService.marcarAsistencia(
        tipo: AttendanceService.entradaAlmuerzo,
      );

      if (response.success) {
        // Recargar asistencias del día para actualizar la UI
        await _loadTodayAttendance();
        _showSuccessMessage(response.message);
      } else {
        _showErrorMessage(response.error ?? 'Error al marcar entrada de almuerzo');
      }
    } catch (e) {
      _showErrorMessage('Error inesperado: $e');
    } finally {
      setState(() {
        _isLunchIn = false;
      });
    }
  }

  Future<void> _checkOut() async {
    if (_isCheckingOut) return;
    
    setState(() {
      _isCheckingOut = true;
    });

    try {
      final response = await AttendanceService.marcarAsistencia(
        tipo: AttendanceService.salida,
      );

      if (response.success) {
        // Recargar asistencias del día para actualizar la UI
        await _loadTodayAttendance();
        _showSuccessMessage(response.message);
      } else {
        _showErrorMessage(response.error ?? 'Error al marcar salida');
      }
    } catch (e) {
      _showErrorMessage('Error inesperado: $e');
    } finally {
      setState(() {
        _isCheckingOut = false;
      });
    }
  }

  Future<void> _logout() async {
    try {
      // Limpiar sesión (token y usuario)
      await TokenService.clearSession();
      print('🚪 AttendanceScreen: Sesión cerrada exitosamente');
      
      // Navegar al login
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/');
      }
    } catch (e) {
      print('❌ AttendanceScreen: Error al cerrar sesión: $e');
      // Aún así navegar al login
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/');
      }
    }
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

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Cerrar',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    
    // Usar las asistencias del servidor para determinar qué botones están disponibles
    final bool hasEntrada = _todayAttendance?.hasAttendanceType(AttendanceService.entrada) ?? false;
    final bool hasSalidaAlmuerzo = _todayAttendance?.hasAttendanceType(AttendanceService.salidaAlmuerzo) ?? false;
    final bool hasEntradaAlmuerzo = _todayAttendance?.hasAttendanceType(AttendanceService.entradaAlmuerzo) ?? false;
    final bool hasSalida = _todayAttendance?.hasAttendanceType(AttendanceService.salida) ?? false;
    
    final bool canCheckIn = !hasEntrada;
    final bool canLunchOut = hasEntrada && !hasSalidaAlmuerzo;
    final bool canLunchIn = hasSalidaAlmuerzo && !hasEntradaAlmuerzo;
    final bool canCheckOut = hasEntradaAlmuerzo && !hasSalida;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de Asistencia'),
        actions: [
          IconButton(
            tooltip: 'Salir',
            onPressed: _logout,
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
                      value: _todayAttendance?.getTimeByType(AttendanceService.entrada) ?? '--:--',
                      color: colors.primary,
                      icon: Icons.login_rounded,
                    ),
                    _SummaryCard(
                      title: 'Salida almuerzo',
                      value: _todayAttendance?.getTimeByType(AttendanceService.salidaAlmuerzo) ?? '--:--',
                      color: Colors.orange,
                      icon: Icons.restaurant_menu,
                    ),
                    _SummaryCard(
                      title: 'Entrada almuerzo',
                      value: _todayAttendance?.getTimeByType(AttendanceService.entradaAlmuerzo) ?? '--:--',
                      color: Colors.teal,
                      icon: Icons.replay_circle_filled,
                    ),
                    _SummaryCard(
                      title: 'Salida trabajo',
                      value: _todayAttendance?.getTimeByType(AttendanceService.salida) ?? '--:--',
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
                            _isLoadingTodayAttendance
                                ? 'Cargando...'
                                : canCheckOut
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
                                  onPressed: (canCheckIn && !_isCheckingIn && !_isLoadingTodayAttendance) ? _checkIn : null,
                                  icon: _isCheckingIn 
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : const Icon(Icons.play_circle_fill_rounded),
                                  label: Text(_isCheckingIn ? 'Marcando...' : 'Registrar Entrada'),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: (canLunchOut && !_isLunchOut && !_isLoadingTodayAttendance) ? _lunchOut : null,
                                  icon: _isLunchOut 
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.restaurant_menu),
                                  label: Text(_isLunchOut ? 'Marcando...' : 'SA ALM'),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: (canLunchIn && !_isLunchIn && !_isLoadingTodayAttendance) ? _lunchIn : null,
                                  icon: _isLunchIn 
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.replay_circle_filled),
                                  label: Text(_isLunchIn ? 'Marcando...' : 'EN ALM'),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: (canCheckOut && !_isCheckingOut && !_isLoadingTodayAttendance) ? _checkOut : null,
                                  icon: _isCheckingOut 
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.stop_circle_outlined),
                                  label: Text(_isCheckingOut ? 'Marcando...' : 'Sa. Trabajo'),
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
                                    onPressed: (canCheckIn && !_isCheckingIn && !_isLoadingTodayAttendance) ? _checkIn : null,
                                    icon: _isCheckingIn 
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          ),
                                        )
                                      : const Icon(Icons.play_circle_fill_rounded),
                                    label: Text(_isCheckingIn ? 'Marcando...' : 'Registrar Entrada'),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: (canLunchOut && !_isLunchOut && !_isLoadingTodayAttendance) ? _lunchOut : null,
                                    icon: _isLunchOut 
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.restaurant_menu),
                                    label: Text(_isLunchOut ? 'Marcando...' : 'Sa. Almuerzo'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: (canLunchIn && !_isLunchIn && !_isLoadingTodayAttendance) ? _lunchIn : null,
                                    icon: _isLunchIn 
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.replay_circle_filled),
                                    label: Text(_isLunchIn ? 'Marcando...' : 'En. Almuerzo'),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: (canCheckOut && !_isCheckingOut && !_isLoadingTodayAttendance) ? _checkOut : null,
                                    icon: _isCheckingOut 
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.stop_circle_outlined),
                                    label: Text(_isCheckingOut ? 'Marcando...' : 'Salida Trabajo'),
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


