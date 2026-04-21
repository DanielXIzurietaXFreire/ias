import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/event.dart';
import '../services/auth_service.dart';
import '../services/event_service.dart';

class EventDetailScreen extends StatefulWidget {
  final EventModel event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> with SingleTickerProviderStateMixin {
  String? _selectedStatus;
  bool _isSaving = false;
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    // Normalizamos el estado actual para que coincida con las opciones mostradas
    _selectedStatus = widget.event.status;
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(String newStatus) async {
    if (newStatus == _selectedStatus) return;

    setState(() => _isSaving = true);
    try {
      final userId = AuthService.currentUser?.uid ?? 'unknown';
      await EventService.updateEventStatus(widget.event.id, newStatus, userId);
      
      if (mounted) {
        setState(() {
          _selectedStatus = newStatus;
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Evento marcado como: $newStatus'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isHighPriority = widget.event.priority.toLowerCase() == 'alta';
    final String formattedDate = DateFormat('dd MMMM, yyyy').format(widget.event.createdAt);
    final String formattedTime = DateFormat('HH:mm:ss a').format(widget.event.createdAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Evento', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen del evento con efecto de brillo si es pendiente
            Stack(
              children: [
                if (_selectedStatus == 'Pendiente')
                  AnimatedBuilder(
                    animation: _glowController,
                    builder: (context, child) {
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFD32F2F).withAlpha((100 * _glowController.value).toInt()),
                              blurRadius: 20 * _glowController.value,
                              spreadRadius: 5 * _glowController.value,
                            )
                          ],
                        ),
                        child: child,
                      );
                    },
                    child: Container(
                      height: 250,
                      width: double.infinity,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: Colors.transparent),
                    ),
                  ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    widget.event.imageUrl.isNotEmpty ? widget.event.imageUrl : 'https://picsum.photos/seed/event${widget.event.id}/800/400',
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 250,
                      width: double.infinity,
                      color: Colors.grey[200],
                      child: const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isHighPriority ? Colors.red : Colors.orange,
                    borderRadius: BorderRadius.circular(10)
                  ),
                  child: Text(
                    'Prioridad ${widget.event.priority}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Text('ID: #${widget.event.id.substring(0, 8).toUpperCase()}', style: const TextStyle(color: Colors.grey)),
              ],
            ),
            
            const SizedBox(height: 16),
            Text(widget.event.description, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF212121))),
            
            const SizedBox(height: 30),
            
            // --- SELECTOR DE ESTADO (SOLO SI ES PENDIENTE O REVISADO ANTIGUO) ---
            // IMPORTANTE: Aseguramos que la comparación de estado sea case-insensitive si es necesario
            if (_selectedStatus == 'Pendiente' || _selectedStatus == 'Revisado') ...[
              const Text('GESTIÓN DE ALARMA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2)),
              const SizedBox(height: 16),
              _buildStatusSelector(),
            ],
            
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 16),
            
            // Datos de la cámara
            _buildInfoRow(Icons.videocam, 'Cámara', widget.event.cameraName),
            _buildInfoRow(Icons.location_on, 'Lugar', widget.event.location),
            _buildInfoRow(Icons.event, 'Fecha de detección', formattedDate),
            _buildInfoRow(Icons.access_time, 'Hora exacta', formattedTime),
            
            // Auditoría de revisión
            if (_selectedStatus != 'Pendiente') ...[
              const SizedBox(height: 8),
              _buildInfoRow(
                Icons.check_circle_outline, 
                'Estado Final', 
                _selectedStatus!.toUpperCase(),
              ),
              FutureBuilder<String>(
                future: AuthService.getUserNameByUid(widget.event.reviewedBy ?? ''),
                builder: (context, snapshot) {
                  return _buildInfoRow(
                    Icons.assignment_ind_rounded, 
                    'Gestionado por', 
                    snapshot.data ?? (snapshot.connectionState == ConnectionState.waiting ? 'Consultando...' : 'Sistema'),
                  );
                },
              ),
            ],

            const SizedBox(height: 32),
            const Text('Análisis Forense', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
              'Este evento fue capturado por el nodo de vigilancia ${widget.event.cameraName}. El sistema de IA analizó la secuencia y determinó una prioridad ${widget.event.priority}. Acción actual: $_selectedStatus.',
              style: const TextStyle(color: Color(0xFF616161), height: 1.5),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusSelector() {
    return Row(
      children: [
        _buildStatusOption('Confirmado', Colors.green, Icons.check_circle_outline),
        const SizedBox(width: 12),
        _buildStatusOption('Falso', Colors.red, Icons.cancel_outlined),
      ],
    );
  }

  Widget _buildStatusOption(String status, Color color, IconData icon) {
    return Expanded(
      child: GestureDetector(
        onTap: _isSaving ? null : () => _updateStatus(status),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: color.withAlpha(100), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: [
              _isSaving ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Icon(icon, color: Colors.white, size: 24),
              const SizedBox(height: 8),
              Text(
                status.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: const Color(0xFFD32F2F)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF424242))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
