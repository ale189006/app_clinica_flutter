import 'package:flutter/material.dart';
import '../models/paciente.dart';
import '../services/api_service.dart';
import '../services/login_service.dart';
import 'historial_screen.dart';

class DetallePacienteScreen extends StatefulWidget {
  final Paciente paciente;

  const DetallePacienteScreen({Key? key, required this.paciente})
      : super(key: key);

  @override
  State<DetallePacienteScreen> createState() => _DetallePacienteScreenState();
}

class _DetallePacienteScreenState extends State<DetallePacienteScreen> {
  Map<String, dynamic>? estadisticas;
  bool isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadEstadisticas();
  }

  Future<void> _loadEstadisticas() async {
    if (widget.paciente.idPaciente == null) {
      setState(() => isLoadingStats = false);
      return;
    }

    setState(() => isLoadingStats = true);
    try {
      final citas = await ApiService.getCitas();
      final pacienteCitas = citas
          .where((c) => c.idPaciente == widget.paciente.idPaciente)
          .toList();

      final total = pacienteCitas.length;
      final atendidas =
          pacienteCitas.where((c) => (c.estado ?? '').toLowerCase() == 'atendida').length;
      final pendientes =
          pacienteCitas.where((c) => (c.estado ?? '').toLowerCase() == 'pendiente').length;
      final canceladas =
          pacienteCitas.where((c) => (c.estado ?? '').toLowerCase() == 'cancelada').length;
      final reprogramadas =
          pacienteCitas.where((c) => (c.estado ?? '').toLowerCase() == 'reprogramada').length;

      setState(() {
        estadisticas = {
          'total_citas': total.toString(),
          'atendidas': atendidas.toString(),
          'pendientes': pendientes.toString(),
          'canceladas': canceladas.toString(),
          'reprogramadas': reprogramadas.toString(),
        };
        isLoadingStats = false;
      });
    } catch (e) {
      setState(() {
        isLoadingStats = false;
        estadisticas = {
          'total_citas': '0',
          'atendidas': '0',
          'pendientes': '0',
          'canceladas': '0',
          'reprogramadas': '0',
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, isWide),
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isWide ? 1000 : double.infinity,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(isWide ? 32 : 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProfileCard(isWide),
                          const SizedBox(height: 20),
                          _buildContactCard(isWide),
                          const SizedBox(height: 20),
                          _buildStatsCard(isWide),
                          const SizedBox(height: 20),
                          _buildActionsCard(isWide),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isWide) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 48 : 20,
        vertical: isWide ? 24 : 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon:
                  const Icon(Icons.arrow_back_rounded, color: Color(0xFF334155)),
              padding: const EdgeInsets.all(12),
              constraints: const BoxConstraints(),
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Detalle del Paciente',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(bool isWide) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF11998E).withOpacity(0.3),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 4,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              size: 50,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '${widget.paciente.nombres} ${widget.paciente.apellidos}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'DNI: ${widget.paciente.dni}',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(bool isWide) {
    return Container(
      padding: const EdgeInsets.all(24),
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF11998E).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.contact_page_rounded,
                  color: Color(0xFF11998E),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Información Personal',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (widget.paciente.edad != null)
            _buildInfoRow(
              Icons.cake_rounded,
              'Edad',
              '${widget.paciente.edad} años',
              const Color(0xFFFFA726),
            ),
          if (widget.paciente.edad != null) const SizedBox(height: 16),
          if (widget.paciente.telefono != null &&
              widget.paciente.telefono!.isNotEmpty)
            _buildInfoRow(
              Icons.phone_rounded,
              'Teléfono',
              widget.paciente.telefono!,
              const Color(0xFF11998E),
            ),
          if (widget.paciente.telefono != null &&
              widget.paciente.telefono!.isNotEmpty)
            const SizedBox(height: 16),
          if (widget.paciente.direccion != null &&
              widget.paciente.direccion!.isNotEmpty)
            _buildInfoRow(
              Icons.home_rounded,
              'Dirección',
              widget.paciente.direccion!,
              const Color(0xFF667EEA),
            ),
          if ((widget.paciente.edad == null) &&
              (widget.paciente.telefono == null ||
                  widget.paciente.telefono!.isEmpty) &&
              (widget.paciente.direccion == null ||
                  widget.paciente.direccion!.isEmpty))
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Sin información adicional',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      IconData icon, String label, String value, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCard(bool isWide) {
    return Container(
      padding: const EdgeInsets.all(24),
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF11998E).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.analytics_rounded,
                  color: Color(0xFF11998E),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Estadísticas de Citas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (isLoadingStats)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else if (estadisticas != null)
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        'Total Citas',
                        estadisticas!['total_citas'].toString(),
                        Icons.calendar_month_rounded,
                        const Color(0xFF667EEA),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatItem(
                        'Atendidas',
                        estadisticas!['atendidas'].toString(),
                        Icons.check_circle_rounded,
                        const Color(0xFF66BB6A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        'Pendientes',
                        estadisticas!['pendientes'].toString(),
                        Icons.schedule_rounded,
                        const Color(0xFFFFA726),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatItem(
                        'Canceladas',
                        estadisticas!['canceladas'].toString(),
                        Icons.cancel_rounded,
                        const Color(0xFFE57373),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        'Reprogramadas',
                        (estadisticas!['reprogramadas']?.toString() ?? '0'),
                        Icons.update_rounded,
                        const Color(0xFF42A5F5),
                      ),
                    ),
                  ],
                ),
              ],
            )
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No se pudieron cargar las estadísticas',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color.withOpacity(0.8),
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActionsCard(bool isWide) {
    return Container(
      padding: const EdgeInsets.all(24),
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF11998E).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.touch_app_rounded,
                  color: Color(0xFF11998E),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Acciones Rápidas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildActionButton(
            icon: Icons.history_rounded,
            title: 'Ver Historial Clínico',
            subtitle: 'Consultar registros médicos',
            color: const Color(0xFF9C27B0),
            onTap: () {
              if (widget.paciente.idPaciente == null) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      HistorialScreen(idPaciente: widget.paciente.idPaciente!),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildActionButton(
            icon: Icons.calendar_today_rounded,
            title: 'Agendar Nueva Cita',
            subtitle: 'Programar consulta médica',
            color: const Color(0xFF667EEA),
            onTap: () {
              // Navegación a pantalla de citas (puedes implementar esto)
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Función en desarrollo'),
                  backgroundColor: const Color(0xFFFFA726),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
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
      ),
    );
  }
}
