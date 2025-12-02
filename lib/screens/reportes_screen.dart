import 'package:flutter/material.dart';
import '../models/cita.dart';
import '../models/doctor.dart';
import '../services/api_service.dart';
import '../services/login_service.dart';
import '../services/drawer_menu.dart';
import 'home_screen.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? resumenGeneral;
  List<dynamic> citasPorDoctor = [];
  List<Cita> _todasCitas = [];
  List<Doctor> _doctores = [];
  bool isLoading = true;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animationController.forward();
    loadReportes();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadReportes() async {
    setState(() => isLoading = true);
    try {
      final resumen = await ApiService.getResumenGeneral();
      final porDoctor = LoginService.isRecepcionista
          ? []
          : await ApiService.getCitasPorDoctor();
      final todas = await ApiService.getCitas();
      final docs = await ApiService.getDoctores();

      if (!mounted) return;
      setState(() {
        if (resumen['success']) {
          resumenGeneral = resumen['data'];
        }
        _todasCitas = todas;
        _doctores = docs;
        citasPorDoctor = _mergeDoctorStatsWithComputed(porDoctor);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Error al cargar reportes'),
          backgroundColor: const Color(0xFFE57373),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  List<dynamic> _mergeDoctorStatsWithComputed(List<dynamic> base) {
    final byId = <int, Map<String, int>>{};
    for (final c in _todasCitas) {
      final id = c.idDoctor;
      final estado = (c.estado ?? '').toLowerCase();
      final m = byId.putIfAbsent(id, () => {'pendientes': 0, 'reprogramadas': 0});
      if (estado == 'pendiente') m['pendientes'] = (m['pendientes'] ?? 0) + 1;
      if (estado == 'reprogramada') m['reprogramadas'] = (m['reprogramadas'] ?? 0) + 1;
    }

    final nameById = {for (final d in _doctores) d.idDoctor!: d.nombreDoctor};

    return base.map((e) {
      final nombre = e['nombre']?.toString();
      int? idMatch;
      for (final entry in nameById.entries) {
        if (entry.value == nombre) {
          idMatch = entry.key;
          break;
        }
      }
      final computed = idMatch != null ? byId[idMatch] : null;
      final pendientesReal = computed?['pendientes']?.toString() ?? e['pendientes']?.toString() ?? '0';
      final reprogReal = computed?['reprogramadas']?.toString() ?? e['reprogramadas']?.toString() ?? '0';
      return {
        ...e,
        'pendientes': pendientesReal,
        'reprogramadas': reprogReal,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWideScreen = size.width > 900;
    final isMediumScreen = size.width > 600 && size.width <= 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      drawer: const DrawerMenu(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, isWideScreen),
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFFFA726),
                      ),
                    )
                  : resumenGeneral == null
                      ? _buildErrorState()
                      : _buildContent(isWideScreen, isMediumScreen),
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
          Builder(
            builder: (context) => Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu_rounded, color: Color(0xFF334155)),
                padding: const EdgeInsets.all(12),
                constraints: const BoxConstraints(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          InkWell(
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFA726), Color(0xFFFB8C00)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.assessment_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Reportes y Estadísticas',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
                letterSpacing: -0.5,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: loadReportes,
              icon: const Icon(Icons.refresh_rounded, color: Color(0xFFFFA726)),
              padding: const EdgeInsets.all(12),
              constraints: const BoxConstraints(),
              tooltip: 'Actualizar',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isWide, bool isMedium) {
    dynamic _count(String nombre) {
      final l = resumenGeneral!['citas_por_estado'] as List?;
      final m = l?.firstWhere(
        (e) => (e['estado']?.toString().toLowerCase() ?? '') == nombre,
        orElse: () => {'cantidad': '0'},
      );
      return m?['cantidad'] ?? '0';
    }
    final pendientes = _count('pendiente');
    final atendidas = _count('atendida');
    final canceladas = _count('cancelada');
    final reprogramadas = _count('reprogramada');

    return RefreshIndicator(
      onRefresh: loadReportes,
      color: const Color(0xFFFFA726),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isWide ? 1400 : double.infinity,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 48 : (isMedium ? 32 : 20),
                vertical: isWide ? 32 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildResumenGeneral(isWide, isMedium),
                  const SizedBox(height: 24),
                  _buildEstadosCitas(atendidas, pendientes, canceladas, reprogramadas),
                  const SizedBox(height: 24),
                  if (resumenGeneral!['top_pacientes'].isNotEmpty)
                    _buildTopPacientes(),
                  if (resumenGeneral!['top_pacientes'].isNotEmpty)
                    const SizedBox(height: 24),
                  if (!LoginService.isRecepcionista)
                    _buildEstadisticasPorDoctor(isWide),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResumenGeneral(bool isWide, bool isMedium) {
    final crossAxisCount = isWide ? 4 : (isMedium ? 2 : 2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Resumen General',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.2,
          children: [
            _buildAnimatedStatCard(
              'Total Citas',
              resumenGeneral!['total_citas'].toString(),
              Icons.calendar_today_rounded,
              const [Color(0xFF00BCD4), Color(0xFF26C6DA)],
              0,
            ),
            _buildAnimatedStatCard(
              'Doctores',
              resumenGeneral!['total_doctores'].toString(),
              Icons.medical_services_rounded,
              const [Color(0xFF667EEA), Color(0xFF764BA2)],
              1,
            ),
            _buildAnimatedStatCard(
              'Pacientes',
              resumenGeneral!['total_pacientes'].toString(),
              Icons.people_rounded,
              const [Color(0xFF11998E), Color(0xFF38EF7D)],
              2,
            ),
            _buildAnimatedStatCard(
              'Pendientes',
              (() {
                final l = resumenGeneral!['citas_por_estado'] as List?;
                final m = l?.firstWhere(
                  (e) => (e['estado']?.toString().toLowerCase() ?? '') == 'pendiente',
                  orElse: () => {'cantidad': '0'},
                );
                return (m?['cantidad'] ?? '0').toString();
              })(),
              Icons.schedule_rounded,
              const [Color(0xFFFFA726), Color(0xFFFB8C00)],
              3,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAnimatedStatCard(
    String title,
    String value,
    IconData icon,
    List<Color> gradient,
    int index,
  ) {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Interval(
              index * 0.1,
              0.5 + (index * 0.1),
              curve: Curves.easeOut,
            ),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: gradient.first.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEstadosCitas(
    dynamic atendidas,
    dynamic pendientes,
    dynamic canceladas,
    dynamic reprogramadas,
  ) {
    return FadeTransition(
      opacity: _animationController,
      child: Container(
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
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.pie_chart_rounded,
                    color: Color(0xFFFFA726),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Estado de Citas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildEstadoRow('Atendidas', atendidas.toString(), const Color(0xFF66BB6A)),
            const Divider(height: 32),
            _buildEstadoRow('Pendientes', pendientes.toString(), const Color(0xFFFFA726)),
            const Divider(height: 32),
            _buildEstadoRow('Canceladas', canceladas.toString(), const Color(0xFFEF5350)),
            const Divider(height: 32),
            _buildEstadoRow('Reprogramadas', reprogramadas.toString(), const Color(0xFF42A5F5)),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadoRow(String label, String cantidad, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF475569),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          cantidad,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildTopPacientes() {
    return FadeTransition(
      opacity: _animationController,
      child: Container(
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
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: Color(0xFF00BCD4),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Pacientes con más citas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: resumenGeneral!['top_pacientes'].length,
              separatorBuilder: (context, index) => const Divider(height: 24),
              itemBuilder: (context, index) {
                final paciente = resumenGeneral!['top_pacientes'][index];
                return Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF00BCD4).withOpacity(0.8),
                            const Color(0xFF00BCD4),
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            paciente['nombre'],
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'DNI: ${paciente['dni']}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00BCD4).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${paciente['total_citas']} citas',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF00BCD4),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadisticasPorDoctor(bool isWide) {
    return FadeTransition(
      opacity: _animationController,
      child: Container(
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
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE7F6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.medical_services_rounded,
                    color: Color(0xFF667EEA),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Estadísticas por Doctor',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: citasPorDoctor.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final doctor = citasPorDoctor[index];
                return _DoctorStatsCard(doctor: doctor);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'No se pudieron cargar los reportes',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorStatsCard extends StatefulWidget {
  final dynamic doctor;

  const _DoctorStatsCard({required this.doctor});

  @override
  State<_DoctorStatsCard> createState() => _DoctorStatsCardState();
}

  class _DoctorStatsCardState extends State<_DoctorStatsCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final total = int.parse(widget.doctor['total_citas'].toString());
    final atendidas = int.parse(widget.doctor['atendidas'].toString());
    final pendientes = int.parse(widget.doctor['pendientes'].toString());
    final canceladas = int.parse(widget.doctor['canceladas'].toString());
    final reprogramadas = int.parse((widget.doctor['reprogramadas'] ?? '0').toString());

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xFFEDE7F6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.medical_services_rounded,
                      color: Color(0xFF667EEA),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.doctor['nombre'],
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.doctor['especialidad'],
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF667EEA).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$total citas',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF667EEA),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF94A3B8),
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildMiniStat('Atendidas', atendidas.toString(), const Color(0xFF66BB6A)),
                  Container(width: 1, height: 40, color: const Color(0xFFE2E8F0)),
                  _buildMiniStat('Pendientes', pendientes.toString(), const Color(0xFFFFA726)),
                  Container(width: 1, height: 40, color: const Color(0xFFE2E8F0)),
                  _buildMiniStat('Canceladas', canceladas.toString(), const Color(0xFFEF5350)),
                  Container(width: 1, height: 40, color: const Color(0xFFE2E8F0)),
                  _buildMiniStat('Reprogramadas', reprogramadas.toString(), const Color(0xFF42A5F5)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Column(
      children: [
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
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }
}
