import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/login_service.dart';
import '../models/cita.dart';
import '../models/estado_cita.dart';
import '../models/doctor.dart';
import '../models/paciente.dart';
import 'historial_screen.dart';
import 'detalle_cita_screen.dart';
import '../services/drawer_menu.dart';

class CitasScreen extends StatefulWidget {
  const CitasScreen({super.key});

  @override
  State<CitasScreen> createState() => _CitasScreenState();
}

class _CitasScreenState extends State<CitasScreen>
    with SingleTickerProviderStateMixin {
  List<Cita> citas = [];
  List<Cita> filteredCitas = [];
  bool isLoading = true;
  List<EstadoCita> estados = [];
  List<Doctor> doctores = [];
  List<Paciente> pacientes = [];
  Map<int, Doctor> docById = {};
  Map<int, Paciente> pacById = {};

  int? filtroDoctorId;
  int? filtroEstadoId;
  DateTime? filtroFecha;
  String searchText = '';

  late AnimationController _animationController;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animationController.forward();
    loadCitas();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadCitas() async {
    setState(() => isLoading = true);
    try {
      List<Cita> data;
      if (LoginService.isDoctor) {
        final idDoc = LoginService.currentUser?.idDoctor;
        if (idDoc == null) {
          data = [];
        } else {
          data = await ApiService.getCitasDeDoctor(idDoc);
          final p = await ApiService.getPacientesPorDoctor(idDoc);
          // Cargar todos los doctores para tener información completa
          final d = await ApiService.getDoctores();
          pacientes = p;
          doctores = d;
          pacById = {
            for (var x in p)
              if (x.idPaciente != null) x.idPaciente!: x
          };
          docById = {
            for (var x in d)
              if (x.idDoctor != null) x.idDoctor!: x
          };
        }
      } else {
        data = await ApiService.getCitas();
        final d = await ApiService.getDoctores();
        final p = await ApiService.getPacientes();
        doctores = d;
        pacientes = p;
        docById = {
          for (var x in d)
            if (x.idDoctor != null) x.idDoctor!: x
        };
        pacById = {
          for (var x in p)
            if (x.idPaciente != null) x.idPaciente!: x
        };
      }
      final est = await ApiService.getEstadosCita();
      if (!mounted) return;
      setState(() {
        citas = data;
        estados = est;
        isLoading = false;
        _applyFilters();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Error al cargar citas'),
          backgroundColor: const Color(0xFFE57373),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _applyFilters() {
    List<Cita> base = List.from(citas);
    if (!LoginService.isDoctor) {
      if (filtroDoctorId != null) {
        base = base.where((c) => c.idDoctor == filtroDoctorId).toList();
      }
      if (filtroEstadoId != null) {
        base = base.where((c) => c.idEstado == filtroEstadoId).toList();
      }
      if (filtroFecha != null) {
        final f = filtroFecha!.toIso8601String().substring(0, 10);
        base = base
            .where((c) => c.fecha.toIso8601String().substring(0, 10) == f)
            .toList();
      }
    } else {
      if (filtroEstadoId != null) {
        base = base.where((c) => c.idEstado == filtroEstadoId).toList();
      }
      if (filtroFecha != null) {
        final f = filtroFecha!.toIso8601String().substring(0, 10);
        base = base
            .where((c) => c.fecha.toIso8601String().substring(0, 10) == f)
            .toList();
      }
    }
    if (searchText.isNotEmpty) {
      final q = searchText.toLowerCase();
      base = base.where((c) {
        final pac = pacById[c.idPaciente];
        final name = pac?.nombres.toLowerCase() ?? '';
        final dni = pac?.dni.toLowerCase() ?? '';
        return name.contains(q) || dni.contains(q);
      }).toList();
    }
    setState(() => filteredCitas = base);
  }

  Future<void> _pickFecha() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: filtroFecha ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF00BCD4),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        filtroFecha = picked;
        _applyFilters();
      });
    }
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
                        color: Color(0xFF00BCD4),
                      ),
                    )
                  : citas.isEmpty
                      ? _buildEmptyState()
                      : _buildContent(isWideScreen, isMediumScreen),
            ),
          ],
        ),
      ),
      floatingActionButton: LoginService.isDoctor
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showEditarCita(null),
              backgroundColor: const Color(0xFF00BCD4),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text(
                'Nueva Cita',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              elevation: 4,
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Citas Médicas',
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
              color: const Color(0xFFF0F9FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: () {
                setState(() => _showFilters = !_showFilters);
              },
              icon: Icon(
                _showFilters ? Icons.filter_alt : Icons.filter_alt_outlined,
                color: const Color(0xFF00BCD4),
              ),
              padding: const EdgeInsets.all(12),
              constraints: const BoxConstraints(),
              tooltip: 'Filtros',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isWide, bool isMedium) {
    return RefreshIndicator(
      onRefresh: loadCitas,
      color: const Color(0xFF00BCD4),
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
                  _buildStats(isWide, isMedium),
                  if (_showFilters) ...[
                    const SizedBox(height: 24),
                    _buildFilters(isWide, isMedium),
                  ],
                  const SizedBox(height: 24),
                  _buildCitasList(isWide, isMedium),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStats(bool isWide, bool isMedium) {
    final total = filteredCitas.length;
    final pendientes = filteredCitas
        .where((c) => (c.estado ?? '').toLowerCase() == 'pendiente')
        .length;
    final atendidas = filteredCitas
        .where((c) => (c.estado ?? '').toLowerCase() == 'atendida')
        .length;

    return FadeTransition(
      opacity: _animationController,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF00BCD4), Color(0xFF26C6DA)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00BCD4).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(child: _buildStatItem('Total', total.toString(), Icons.event_available_rounded)),
            Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
            Expanded(child: _buildStatItem('Pendientes', pendientes.toString(), Icons.schedule_rounded)),
            Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
            Expanded(child: _buildStatItem('Atendidas', atendidas.toString(), Icons.check_circle_rounded)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.9), size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withOpacity(0.9),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(bool isWide, bool isMedium) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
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
                  color: const Color(0xFFF0F9FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.filter_list_rounded,
                  color: Color(0xFF00BCD4),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Filtros',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    filtroDoctorId = null;
                    filtroEstadoId = null;
                    filtroFecha = null;
                    searchText = '';
                    _applyFilters();
                  });
                },
                icon: const Icon(Icons.clear_all_rounded, size: 18),
                label: const Text('Limpiar'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              if (!LoginService.isDoctor)
                SizedBox(
                  width: isWide ? 280 : (isMedium ? 250 : double.infinity),
                  child: _buildFilterDropdown<int?>(
                    value: filtroDoctorId,
                    icon: Icons.medical_services_rounded,
                    label: 'Doctor',
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Todos los doctores', overflow: TextOverflow.ellipsis),
                    ),
                    ...doctores.map(
                      (d) => DropdownMenuItem<int?>(
                        value: d.idDoctor,
                        child: Text(
                          '${d.nombreDoctor} (${d.especialidadNombre ?? ''})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                    onChanged: (v) {
                      setState(() {
                        filtroDoctorId = v;
                        _applyFilters();
                      });
                    },
                  ),
                ),
              SizedBox(
                width: isWide ? 220 : (isMedium ? 200 : double.infinity),
                child: _buildFilterDropdown<int?>(
                  value: filtroEstadoId,
                  icon: Icons.flag_rounded,
                  label: 'Estado',
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Todos los estados'),
                    ),
                    ...estados.map(
                      (e) => DropdownMenuItem<int?>(
                        value: e.idEstado,
                        child: Text(e.estado),
                      ),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() {
                      filtroEstadoId = v;
                      _applyFilters();
                    });
                  },
                ),
              ),
              SizedBox(
                width: isWide ? 220 : (isMedium ? 200 : double.infinity),
                child: _buildDateFilter(),
              ),
              SizedBox(
                width: isWide ? 320 : double.infinity,
                child: _buildSearchField(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown<T>({
    required T value,
    required IconData icon,
    required String label,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonFormField<T>(
        value: value,
        items: items,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
        isDense: true,
        isExpanded: true,
        iconSize: 18,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            fontSize: 12,
            color: Color(0xFF00BCD4),
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Icon(icon, size: 20, color: const Color(0xFF64748B)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        dropdownColor: Colors.white,
      ),
    );
  }

  Widget _buildDateFilter() {
    return InkWell(
      onTap: _pickFecha,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.date_range_rounded,
              size: 20,
              color: Color(0xFF64748B),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                filtroFecha == null
                    ? 'Seleccionar fecha'
                    : filtroFecha!.toLocal().toString().substring(0, 10),
                style: TextStyle(
                  fontSize: 15,
                  color: filtroFecha == null
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF1E293B),
                ),
              ),
            ),
            if (filtroFecha != null)
              InkWell(
                onTap: () {
                  setState(() {
                    filtroFecha = null;
                    _applyFilters();
                  });
                },
                child: const Icon(
                  Icons.clear_rounded,
                  size: 18,
                  color: Color(0xFF94A3B8),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        onChanged: (v) {
          setState(() {
            searchText = v.trim();
            _applyFilters();
          });
        },
        decoration: const InputDecoration(
          hintText: 'Buscar por nombre o DNI...',
          prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF64748B)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildCitasList(bool isWide, bool isMedium) {
    if (filteredCitas.isEmpty) {
      return Center(
        child: Container(
          margin: const EdgeInsets.all(40),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              const Text(
                'No se encontraron citas',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Resultados',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF00BCD4).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${filteredCitas.length}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00BCD4),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...filteredCitas.asMap().entries.map((entry) {
          return _buildAnimatedCitaCard(entry.value, entry.key, isWide);
        }).toList(),
      ],
    );
  }

  Widget _buildAnimatedCitaCard(Cita cita, int index, bool isWide) {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Interval(
              index * 0.05,
              0.4 + (index * 0.05),
              curve: Curves.easeOut,
            ),
          ),
        ),
        child: _CitaCard(
          cita: cita,
          paciente: pacById[cita.idPaciente],
          doctor: docById[cita.idDoctor],
          estados: estados,
          onTap: () => _openCitaDetail(cita),
          onEstadoChanged: (idEstado) => _actualizarEstado(cita, idEstado),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: FadeTransition(
        opacity: _animationController,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.calendar_today_rounded,
                size: 80,
                color: const Color(0xFF00BCD4).withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              LoginService.isDoctor
                  ? 'Aún no tienes citas asignadas'
                  : 'No hay citas registradas',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              LoginService.isDoctor
                  ? 'Las citas aparecerán aquí cuando sean agendadas'
                  : 'Comienza agregando tu primera cita',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openCitaDetail(Cita cita) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetalleCitaScreen(
          cita: cita,
          paciente: pacById[cita.idPaciente],
          doctor: docById[cita.idDoctor],
          estados: estados,
        ),
      ),
    );
    if (result == true) loadCitas();
  }

  void _showEditarCita(Cita? cita) async {
    final isEdit = cita != null;
    int? selPacienteId = cita?.idPaciente;
    int? selDoctorId = cita?.idDoctor;
    DateTime selFecha = cita?.fecha ?? DateTime.now();
    final horaCtrl = TextEditingController(text: cita?.hora ?? '09:00');
    final motivoCtrl = TextEditingController(text: cita?.motivo ?? '');
    String meridio = 'AM';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.event_available_rounded,
                color: Color(0xFF00BCD4),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(isEdit ? 'Editar Cita' : 'Nueva Cita'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: selPacienteId,
                items: pacientes
                    .map(
                      (p) => DropdownMenuItem<int>(
                        value: p.idPaciente!,
                        child: Text('${p.nombres} ${p.apellidos ?? ''} (${p.dni})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => selPacienteId = v,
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
                items: doctores
                    .map(
                      (d) => DropdownMenuItem<int>(
                        value: d.idDoctor!,
                        child: Text('${d.nombreDoctor} (${d.especialidadNombre ?? ''})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => selDoctorId = v,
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
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.light(
                            primary: Color(0xFF00BCD4),
                          ),
                        ),
                        child: child!,
                      );
                    },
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
                      onChanged: (v) {
                        meridio = v ?? 'AM';
                      },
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
                  if (selPacienteId == null || selDoctorId == null) return;
                  final parts = horaCtrl.text.split(':');
                  int hh = int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 0;
                  final mm = parts.length > 1 ? parts[1] : '00';
                  if (meridio == 'PM' && hh < 12) hh += 12;
                  if (meridio == 'AM' && hh == 12) hh = 0;
                  final hora24 = '${hh.toString().padLeft(2, '0')}:$mm';
                  final c = Cita(
                    idCita: cita?.idCita,
                    idPaciente: selPacienteId!,
                    idDoctor: selDoctorId!,
                    fecha: selFecha,
                    hora: hora24,
                    motivo: motivoCtrl.text,
                    idEstado: cita?.idEstado ?? 1,
                  );
              final res = isEdit
                  ? await ApiService.updateCita(c)
                  : await ApiService.insertCita(c);
              if (!mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(res['message']?.toString() ?? 'Guardado'),
                  backgroundColor: const Color(0xFF00BCD4),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
              if (res['success'] == true) loadCitas();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00BCD4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _actualizarEstado(Cita c, int idEstado) async {
    final res = await ApiService.updateEstadoCita(c.idCita!, idEstado);
    if (!mounted) return;
    if (res['success'] == true) {
      await loadCitas();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message']?.toString() ?? 'No se pudo actualizar'),
          backgroundColor: const Color(0xFFE57373),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }
}

// Card de Cita
class _CitaCard extends StatelessWidget {
  final Cita cita;
  final Paciente? paciente;
  final Doctor? doctor;
  final List<EstadoCita> estados;
  final VoidCallback onTap;
  final Function(int) onEstadoChanged;

  const _CitaCard({
    required this.cita,
    required this.paciente,
    required this.doctor,
    required this.estados,
    required this.onTap,
    required this.onEstadoChanged,
  });

  Color _getEstadoColor() {
    switch (cita.estado?.toLowerCase()) {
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

  @override
  Widget build(BuildContext context) {
    final estadoColor = _getEstadoColor();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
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
                        Icons.event_available_rounded,
                        color: estadoColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            paciente != null
                                ? '${paciente!.nombres} ${paciente!.apellidos}'
                                : 'Paciente #${cita.idPaciente}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'DNI: ${paciente?.dni ?? '-'}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<int>(
                      onSelected: onEstadoChanged,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      itemBuilder: (context) => estados
                          .map(
                            (e) => PopupMenuItem(
                              value: e.idEstado,
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: _getColorForEstado(e.estado),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(e.estado),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: estadoColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: estadoColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              cita.estado ?? 'Estado',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: estadoColor,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_drop_down_rounded,
                              color: estadoColor,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        Icons.calendar_today_rounded,
                        cita.fecha.toLocal().toString().substring(0, 10),
                      ),
                    ),
                    Expanded(
                      child: _buildInfoItem(
                        Icons.access_time_rounded,
                        cita.hora,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildInfoItem(
                  Icons.medical_services_rounded,
                  '${doctor?.nombreDoctor ?? 'Doctor #${cita.idDoctor}'}${doctor?.especialidadNombre != null ? ' • ${doctor!.especialidadNombre}' : ''}',
                ),
                if (cita.motivo != null && cita.motivo!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildInfoItem(
                    Icons.description_rounded,
                    cita.motivo!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: const Color(0xFF94A3B8),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF475569),
            ),
          ),
        ),
      ],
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
