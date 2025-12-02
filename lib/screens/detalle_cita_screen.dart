import 'package:flutter/material.dart';
import '../models/cita.dart';
import '../models/paciente.dart';
import '../models/doctor.dart';
import '../models/estado_cita.dart';
import '../services/api_service.dart';
import '../services/login_service.dart';
import '../models/historial.dart';
import 'historial_screen.dart';

class DetalleCitaScreen extends StatefulWidget {
  final Cita cita;
  final Paciente? paciente;
  final Doctor? doctor;
  final List<EstadoCita> estados;

  const DetalleCitaScreen({
    super.key,
    required this.cita,
    this.paciente,
    this.doctor,
    required this.estados,
  });

  @override
  State<DetalleCitaScreen> createState() => _DetalleCitaScreenState();
}

class _DetalleCitaScreenState extends State<DetalleCitaScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late int _estadoActual;
  bool _historialExiste = false;

  @override
  void initState() {
    super.initState();
    _estadoActual = widget.cita.idEstado;
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animationController.forward();
    _checkHistorial();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getEstadoColor() {
    final estado = widget.estados
        .firstWhere(
          (e) => e.idEstado == _estadoActual,
          orElse: () => widget.estados.first,
        )
        .estado;

    switch (estado.toLowerCase()) {
      case 'pendiente':
        return const Color(0xFFFFA726);
      case 'atendida':
        return const Color(0xFF66BB6A);
      case 'cancelada':
        return const Color(0xFFEF5350);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  bool _puedeEditar() {
    final nombre = widget.estados
        .firstWhere(
          (e) => e.idEstado == _estadoActual,
          orElse: () => widget.estados.first,
        )
        .estado
        .toLowerCase();
    return nombre == 'pendiente' || nombre == 'reprogramada';
  }

  Future<void> _checkHistorial() async {
    try {
      final hs = await ApiService.getHistorialesPorPaciente(widget.cita.idPaciente);
      final exists = hs.any((h) => h.idCita == widget.cita.idCita);
      if (!mounted) return;
      setState(() => _historialExiste = exists);
    } catch (_) {}
  }

  Future<void> _cambiarEstado(int nuevoEstado) async {
    final res = await ApiService.updateEstadoCita(
      widget.cita.idCita!,
      nuevoEstado,
    );

    if (!mounted) return;

    if (res['success'] == true) {
      setState(() => _estadoActual = nuevoEstado);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Estado actualizado'),
          backgroundColor: const Color(0xFF66BB6A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message']?.toString() ?? 'Error al actualizar'),
          backgroundColor: const Color(0xFFE57373),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final estadoColor = _getEstadoColor();
    final estadoNombre = widget.estados
        .firstWhere(
          (e) => e.idEstado == _estadoActual,
          orElse: () => widget.estados.first,
        )
        .estado;
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          _buildAppBar(estadoColor, estadoNombre),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWide ? 1000 : double.infinity,
                ),
                child: Padding(
                  padding: EdgeInsets.all(isWide ? 32 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPacienteCard(),
                      const SizedBox(height: 16),
                      _buildDoctorCard(),
                      const SizedBox(height: 16),
                      _buildDetallesCitaCard(),
                      const SizedBox(height: 16),
                      _buildEstadoCard(estadoColor, estadoNombre),
                      const SizedBox(height: 16),
                      _buildAccionesCard(),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(Color estadoColor, String estadoNombre) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: estadoColor,
      leading: IconButton(
        onPressed: () => Navigator.pop(context, true),
        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: FadeTransition(
          opacity: _animationController,
          child: const Text(
            'Detalle de Cita',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                estadoColor,
                estadoColor.withOpacity(0.8),
              ],
            ),
          ),
          child: Center(
            child: FadeTransition(
              opacity: _animationController,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.event_available_rounded,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      estadoNombre,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPacienteCard() {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.1, 0.5, curve: Curves.easeOut),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF11998E).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Color(0xFF11998E),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Información del Paciente',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildInfoRow(
                Icons.badge_rounded,
                'Nombre',
                widget.paciente != null
                    ? '${widget.paciente!.nombres} ${widget.paciente!.apellidos}'
                    : 'Paciente #${widget.cita.idPaciente}',
              ),
              const Divider(height: 24),
              _buildInfoRow(
                Icons.fingerprint_rounded,
                'DNI',
                widget.paciente?.dni ?? '-',
              ),
              const Divider(height: 24),
              _buildInfoRow(
                Icons.cake_rounded,
                'Edad',
                widget.paciente?.edad?.toString() ?? '-',
              ),
              const Divider(height: 24),
              _buildInfoRow(
                Icons.phone_rounded,
                'Teléfono',
                widget.paciente?.telefono ?? '-',
              ),
              if (widget.paciente?.direccion != null &&
                  widget.paciente!.direccion!.isNotEmpty) ...[
                const Divider(height: 24),
                _buildInfoRow(
                  Icons.location_on_rounded,
                  'Dirección',
                  widget.paciente!.direccion!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorCard() {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.2, 0.6, curve: Curves.easeOut),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF667EEA).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.medical_services_rounded,
                      color: Color(0xFF667EEA),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Doctor Asignado',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildInfoRow(
                Icons.person_rounded,
                'Nombre',
                widget.doctor?.nombreDoctor ?? 'Doctor #${widget.cita.idDoctor}',
              ),
              if (widget.doctor?.especialidadNombre != null &&
                  widget.doctor!.especialidadNombre!.isNotEmpty) ...[
                const Divider(height: 24),
                _buildInfoRow(
                  Icons.local_hospital_rounded,
                  'Especialidad',
                  widget.doctor!.especialidadNombre!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetallesCitaCard() {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.3, 0.7, curve: Curves.easeOut),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B6B).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.event_note_rounded,
                      color: Color(0xFFFF6B6B),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Detalles de la Cita',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildInfoRow(
                Icons.calendar_today_rounded,
                'Fecha',
                widget.cita.fecha.toLocal().toString().substring(0, 10),
              ),
              const Divider(height: 24),
              _buildInfoRow(
                Icons.access_time_rounded,
                'Hora',
                widget.cita.hora,
              ),
              if (widget.cita.motivo != null &&
                  widget.cita.motivo!.isNotEmpty) ...[
                const Divider(height: 24),
                _buildInfoRow(
                  Icons.description_rounded,
                  'Motivo',
                  widget.cita.motivo!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEstadoCard(Color estadoColor, String estadoNombre) {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.4, 0.8, curve: Curves.easeOut),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: estadoColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.flag_rounded,
                      color: estadoColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Estado de la Cita',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: estadoColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: estadoColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      estadoNombre,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: estadoColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Cambiar estado:',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.estados.map((estado) {
                  final isSelected = estado.idEstado == _estadoActual;
                  final color = _getColorForEstado(estado.estado);
                  final currentName = widget.estados
                      .firstWhere(
                        (e) => e.idEstado == _estadoActual,
                        orElse: () => widget.estados.first,
                      )
                      .estado
                      .toLowerCase();
                  final bloqueado = currentName == 'atendida' || currentName == 'cancelada';

                  return InkWell(
                    onTap: bloqueado && !isSelected
                        ? null
                        : () => _cambiarEstado(estado.idEstado!),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color
                            : color.withOpacity(bloqueado && !isSelected ? 0.05 : 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: color,
                          width: isSelected ? 0 : (bloqueado && !isSelected ? 0.5 : 1),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white
                                  : color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            estado.estado,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : (bloqueado && !isSelected ? color.withOpacity(0.6) : color),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccionesCard() {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.5, 0.9, curve: Curves.easeOut),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF9C27B0).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.dashboard_customize_rounded,
                      color: Color(0xFF9C27B0),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Acciones',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (LoginService.isDoctor &&
                  widget.estados
                          .firstWhere(
                            (e) => e.idEstado == _estadoActual,
                            orElse: () => widget.estados.first,
                          )
                          .estado
                          .toLowerCase() ==
                      'atendida' &&
                  !_historialExiste)
                _buildActionButton(
                  icon: Icons.note_add_rounded,
                  label: 'Agregar Historial',
                  color: const Color(0xFF9C27B0),
                  onTap: _agregarHistorialDesdeCita,
                ),
              if (LoginService.isDoctor &&
                  widget.estados
                          .firstWhere(
                            (e) => e.idEstado == _estadoActual,
                            orElse: () => widget.estados.first,
                          )
                          .estado
                          .toLowerCase() ==
                      'atendida' &&
                  !_historialExiste)
                const SizedBox(height: 12),
              if (_puedeEditar())
                _buildActionButton(
                  icon: Icons.edit_calendar_rounded,
                  label: 'Editar Cita',
                  color: const Color(0xFF00BCD4),
                  onTap: _editarCitaDialog,
                ),
              if (_puedeEditar()) const SizedBox(height: 12),
              if (_historialExiste)
                _buildActionButton(
                  icon: Icons.history_rounded,
                  label: 'Ver Historial Clínico',
                  color: const Color(0xFF9C27B0),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HistorialScreen(
                          idCita: widget.cita.idCita,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _editarCitaDialog() async {
    final d = await ApiService.getDoctores();
    final p = await ApiService.getPacientes();
    int selPacienteId = widget.cita.idPaciente;
    int selDoctorId = widget.cita.idDoctor;
    DateTime selFecha = widget.cita.fecha;
    final horaCtrl = TextEditingController(text: widget.cita.hora);
    final motivoCtrl = TextEditingController(text: widget.cita.motivo ?? '');
    String meridio = 'AM';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Editar Cita'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: selPacienteId,
                items: p
                    .map(
                      (x) => DropdownMenuItem<int>(
                        value: x.idPaciente!,
                        child: Text('${x.nombres} ${x.apellidos ?? ''} (${x.dni})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => selPacienteId = v ?? selPacienteId,
                decoration: InputDecoration(
                  labelText: 'Paciente',
                  prefixIcon: const Icon(Icons.person_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: selDoctorId,
                items: d
                    .map(
                      (x) => DropdownMenuItem<int>(
                        value: x.idDoctor!,
                        child: Text('${x.nombreDoctor} (${x.especialidadNombre ?? ''})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => selDoctorId = v ?? selDoctorId,
                decoration: InputDecoration(
                  labelText: 'Doctor',
                  prefixIcon: const Icon(Icons.medical_services_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selFecha,
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                  );
                  if (picked != null) selFecha = picked;
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Fecha',
                    prefixIcon: const Icon(Icons.calendar_today_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(selFecha.toLocal().toString().substring(0, 10)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: horaCtrl,
                      decoration: InputDecoration(
                        labelText: 'Hora (hh:mm)',
                        prefixIcon: const Icon(Icons.access_time_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 100,
                    child: DropdownButtonFormField<String>(
                      value: meridio,
                      items: const [
                        DropdownMenuItem(value: 'AM', child: Text('AM')),
                        DropdownMenuItem(value: 'PM', child: Text('PM')),
                      ],
                      onChanged: (v) => meridio = v ?? 'AM',
                      decoration: InputDecoration(
                        labelText: 'AM/PM',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: motivoCtrl,
                decoration: InputDecoration(
                  labelText: 'Motivo de consulta',
                  prefixIcon: const Icon(Icons.description_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final parts = horaCtrl.text.split(':');
              int hh = int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 0;
              final mm = parts.length > 1 ? parts[1] : '00';
              if (meridio == 'PM' && hh < 12) hh += 12;
              if (meridio == 'AM' && hh == 12) hh = 0;
              final hora24 = '${hh.toString().padLeft(2, '0')}:$mm';
              final c = Cita(
                idCita: widget.cita.idCita,
                idPaciente: selPacienteId,
                idDoctor: selDoctorId,
                fecha: selFecha,
                hora: hora24,
                motivo: motivoCtrl.text,
                idEstado: _estadoActual,
              );
              final res = await ApiService.updateCita(c);
              if (!mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(res['message']?.toString() ?? 'Guardado'),
                  backgroundColor: const Color(0xFF00BCD4),
                ),
              );
              if (res['success'] == true) Navigator.pop(context, true);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _agregarHistorialDesdeCita() async {
    final diagCtrl = TextEditingController();
    final tratCtrl = TextEditingController();
    final obsCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Registrar Historial'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: diagCtrl,
                decoration: const InputDecoration(
                  labelText: 'Diagnóstico',
                  prefixIcon: Icon(Icons.healing_rounded),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: tratCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tratamiento',
                  prefixIcon: Icon(Icons.medication_rounded),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: obsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Observaciones',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final h = HistorialClinico(
                idCita: widget.cita.idCita!,
                diagnostico: diagCtrl.text,
                tratamiento: tratCtrl.text,
                observaciones: obsCtrl.text,
                idDoctor: LoginService.currentUser?.idDoctor,
              );
              final res = await ApiService.insertHistorial(h);
              if (!mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(res['message']?.toString() ?? 'Guardado'),
                  backgroundColor: res['success'] == true
                      ? const Color(0xFF66BB6A)
                      : const Color(0xFFE57373),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
              if (res['success'] == true) {
                await _checkHistorial();
                setState(() {});
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: const Color(0xFF94A3B8),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF1E293B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: color,
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorForEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return const Color(0xFFFFA726);
      case 'atendida':
        return const Color(0xFF66BB6A);
      case 'cancelada':
        return const Color(0xFFEF5350);
      default:
        return const Color(0xFF94A3B8);
    }
  }
}
