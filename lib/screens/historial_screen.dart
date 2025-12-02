import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/login_service.dart';
import '../models/historial.dart';
import '../models/cita.dart';
import '../models/paciente.dart';
import '../models/doctor.dart';
import '../services/drawer_menu.dart';

class HistorialScreen extends StatefulWidget {
  final int? idPaciente;
  final int? idCita;
  const HistorialScreen({super.key, this.idPaciente, this.idCita});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen>
    with SingleTickerProviderStateMixin {
  List<HistorialClinico> historiales = [];
  bool isLoading = true;
  String _searchText = '';
  late AnimationController _animationController;
  List<Paciente> pacientes = [];
  Map<int, Paciente> pacById = {};

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    loadHistorial();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadHistorial() async {
    setState(() => isLoading = true);
    try {
      List<HistorialClinico> data;
      if (LoginService.isDoctor) {
        final idDoc = LoginService.currentUser?.idDoctor;
        if (idDoc == null) {
          data = [];
        } else {
          data = await ApiService.getHistorialesPorDoctor(idDoc);
        }
        if (widget.idCita != null) {
          data = data.where((h) => h.idCita == widget.idCita).toList();
        } else if (widget.idPaciente != null) {
          data = data.where((h) => h.idPaciente == widget.idPaciente).toList();
        }
        if (LoginService.currentUser?.idDoctor != null) {
          final p = await ApiService.getPacientesPorDoctor(LoginService.currentUser!.idDoctor!);
          pacientes = p;
          pacById = {
            for (var x in p)
              if (x.idPaciente != null) x.idPaciente!: x
          };
        }
      } else {
        if (widget.idCita != null) {
          data = await ApiService.getHistoriales();
          data = data.where((h) => h.idCita == widget.idCita).toList();
        } else {
          data = widget.idPaciente == null
              ? await ApiService.getHistoriales()
              : await ApiService.getHistorialesPorPaciente(widget.idPaciente!);
        }
        final p = await ApiService.getPacientes();
        pacientes = p;
        pacById = {
          for (var x in p)
            if (x.idPaciente != null) x.idPaciente!: x
        };
      }
      if (!mounted) return;
      setState(() {
        historiales = data;
        isLoading = false;
      });
      _animationController.forward();
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Error al cargar historial clínico'),
          backgroundColor: const Color(0xFFE57373),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWideScreen = size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      drawer: (widget.idPaciente == null && widget.idCita == null)
          ? const DrawerMenu()
          : null,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, isWideScreen),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : historiales.isEmpty
                      ? _buildEmptyState()
                      : _buildContent(isWideScreen),
            ),
          ],
        ),
      ),
      floatingActionButton: null,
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
          if (widget.idPaciente == null)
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
            )
          else
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF334155)),
                padding: const EdgeInsets.all(12),
                constraints: const BoxConstraints(),
              ),
            ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF9C27B0).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.assignment_rounded,
              color: Color(0xFF9C27B0),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Historial Clínico',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
              letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF9C27B0).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.folder_open_rounded,
                    size: 18, color: Color(0xFF9C27B0)),
                const SizedBox(width: 6),
                Text(
                  '${historiales.length}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF9C27B0),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: isWide ? 300 : 180,
            child: TextField(
              onChanged: (v) => setState(() => _searchText = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Buscar por paciente...',
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isWide) {
    final list = _searchText.isEmpty
        ? historiales
        : historiales.where((h) {
            final p = h.idPaciente != null ? pacById[h.idPaciente!] : null;
            final name = (p != null
                    ? '${p.nombres} ${p.apellidos}'
                    : (h.nombrePaciente ?? ''))
                .toLowerCase();
            return name.contains(_searchText);
          }).toList();
    return RefreshIndicator(
      onRefresh: loadHistorial,
      color: const Color(0xFF9C27B0),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isWide ? 1400 : double.infinity),
          child: ListView.builder(
            padding: EdgeInsets.all(isWide ? 32 : 16),
            itemCount: list.length,
            itemBuilder: (context, index) {
              return _buildHistorialCard(list[index], index, isWide);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHistorialCard(HistorialClinico h, int index, bool isWide) {
    final canOpen = LoginService.isAdmin || LoginService.isDoctor;

    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.05,
            0.5 + (index * 0.05),
            curve: Curves.easeOut,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: !canOpen
                ? null
                : () async {
                    final r = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetalleHistorialScreen(historial: h),
                      ),
                    );
                    if (r == true) loadHistorial();
                  },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: isWide
                  ? Row(
                      children: [
                        _buildHistorialIcon(),
                        const SizedBox(width: 20),
                        Expanded(child: _buildHistorialInfo(h)),
                        if (canOpen)
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFF94A3B8),
                          ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildHistorialIcon(),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                h.nombrePaciente ?? 'Paciente #${h.idPaciente ?? '-'}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ),
                            if (canOpen)
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFF94A3B8),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        _buildHistorialInfo(h),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistorialIcon() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF9C27B0).withOpacity(0.2),
            const Color(0xFF9C27B0).withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(
        Icons.description_rounded,
        color: Color(0xFF9C27B0),
        size: 28,
      ),
    );
  }

  Widget _buildHistorialInfo(HistorialClinico h) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.person_rounded, size: 16, color: Color(0xFF64748B)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                (() {
                  final p = h.idPaciente != null ? pacById[h.idPaciente!] : null;
                  if (p != null) return '${p.nombres} ${p.apellidos}';
                  return h.nombrePaciente ?? 'Paciente #${h.idPaciente ?? '-'}';
                })(),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.medical_services_rounded,
                size: 16, color: Color(0xFF64748B)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Dr. ${h.nombreDoctor ?? h.idDoctor ?? '-'}',
                style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.healing_rounded, size: 16, color: Color(0xFF64748B)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                h.diagnostico ?? (LoginService.isRecepcionista 
                    ? 'Contenido restringido' 
                    : 'Sin diagnóstico'),
                style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        if (h.fechaRegistro != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 16, color: Color(0xFF64748B)),
              const SizedBox(width: 6),
              Text(
                h.fechaRegistro!.toLocal().toString().substring(0, 10),
                style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Color(0xFFF5F7FA),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.history_rounded,
              size: 80,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            LoginService.isDoctor
                ? 'Aún no tienes historial registrado'
                : 'No hay registros de historial',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            LoginService.isDoctor
                ? 'Los historiales aparecerán aquí cuando los crees'
                : 'El historial clínico aparecerá aquí',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateDialog() async {
    final idDoc = LoginService.currentUser?.idDoctor;
    if (idDoc == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Tu usuario no está vinculado a un doctor'),
          backgroundColor: const Color(0xFFE57373),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    
    List<Cita> citas;
    try {
      citas = await ApiService.getCitasDeDoctor(idDoc);
    } catch (_) {
      citas = [];
    }
    
    Cita? selected;
    final diagCtrl = TextEditingController();
    final tratCtrl = TextEditingController();
    final obsCtrl = TextEditingController();

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF9C27B0).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.add_rounded, color: Color(0xFF9C27B0)),
            ),
            const SizedBox(width: 12),
            const Text('Registrar Historial'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Cita>(
                items: citas
                    .map((c) => DropdownMenuItem<Cita>(
                          value: c,
                          child: Text(
                            '#${c.idCita} • ${c.fecha.toLocal().toString().substring(0, 10)} ${c.hora}',
                          ),
                        ))
                    .toList(),
                onChanged: (v) => selected = v,
                decoration: const InputDecoration(
                  labelText: 'Cita',
                  prefixIcon: Icon(Icons.event_rounded),
                ),
              ),
              const SizedBox(height: 16),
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
              if (selected?.idCita == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Seleccione una cita'),
                    backgroundColor: const Color(0xFFE57373),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
                return;
              }
              final h = HistorialClinico(
                idCita: selected!.idCita!,
                diagnostico: diagCtrl.text,
                tratamiento: tratCtrl.text,
                observaciones: obsCtrl.text,
                idDoctor: idDoc,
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
              if (res['success'] == true) loadHistorial();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9C27B0),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}

// Detalle del Historial
class DetalleHistorialScreen extends StatefulWidget {
  final HistorialClinico historial;
  const DetalleHistorialScreen({super.key, required this.historial});

  @override
  State<DetalleHistorialScreen> createState() => _DetalleHistorialScreenState();
}

class _DetalleHistorialScreenState extends State<DetalleHistorialScreen> {
  late TextEditingController diagnosticoController;
  late TextEditingController tratamientoController;
  late TextEditingController observacionesController;
  Paciente? _paciente;
  Doctor? _doctor;
  Cita? _cita;
  bool _loadingInfo = true;

  bool get canEdit => LoginService.isDoctor;

  @override
  void initState() {
    super.initState();
    diagnosticoController =
        TextEditingController(text: widget.historial.diagnostico ?? '');
    tratamientoController =
        TextEditingController(text: widget.historial.tratamiento ?? '');
    observacionesController =
        TextEditingController(text: widget.historial.observaciones ?? '');
    _loadRelatedInfo();
  }

  @override
  void dispose() {
    diagnosticoController.dispose();
    tratamientoController.dispose();
    observacionesController.dispose();
    super.dispose();
  }

  Future<void> _loadRelatedInfo() async {
    try {
      Paciente? p;
      Doctor? d;
      Cita? c;
      if (widget.historial.idPaciente != null) {
        final plist = LoginService.isDoctor && LoginService.currentUser?.idDoctor != null
            ? await ApiService.getPacientesPorDoctor(LoginService.currentUser!.idDoctor!)
            : await ApiService.getPacientes();
        for (final x in plist) {
          if (x.idPaciente == widget.historial.idPaciente) {
            p = x;
            break;
          }
        }
      }
      final dlist = await ApiService.getDoctores();
      for (final x in dlist) {
        if (x.idDoctor == widget.historial.idDoctor) {
          d = x;
          break;
        }
      }
      final clist = await ApiService.getCitas();
      for (final x in clist) {
        if (x.idCita == widget.historial.idCita) {
          c = x;
          break;
        }
      }
      if (!mounted) return;
      setState(() {
        _paciente = p;
        _doctor = d;
        _cita = c;
        _loadingInfo = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingInfo = false);
    }
  }

  Future<void> _guardar() async {
    final h = HistorialClinico(
      idHistorial: widget.historial.idHistorial,
      idCita: widget.historial.idCita,
      diagnostico: diagnosticoController.text,
      tratamiento: tratamientoController.text,
      observaciones: observacionesController.text,
      idDoctor: LoginService.currentUser?.idDoctor,
    );
    final res = await ApiService.insertHistorial(h);
    if (!mounted) return;
    if (res['success'] == true) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message']?.toString() ?? 'No se pudo guardar'),
          backgroundColor: const Color(0xFFE57373),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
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
                      maxWidth: isWide ? 800 : double.infinity,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(isWide ? 32 : 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoCard(),
                          const SizedBox(height: 20),
                          _buildFormCard(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (canEdit) _buildBottomBar(),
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
              icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF334155)),
              padding: const EdgeInsets.all(12),
              constraints: const BoxConstraints(),
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF9C27B0).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.description_rounded,
              color: Color(0xFF9C27B0),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Detalle Historial',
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

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Datos del Paciente',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            Icons.person_rounded,
            'Paciente',
            _paciente != null
                ? '${_paciente!.nombres} ${_paciente!.apellidos}'
                : (widget.historial.nombrePaciente ??
                    'Paciente #${widget.historial.idPaciente ?? '-'}'),
          ),
          if (_paciente != null) ...[
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.badge_rounded,
              'DNI',
              _paciente!.dni,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.cake_rounded,
              'Edad',
              _paciente!.edad?.toString() ?? '-',
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.phone_rounded,
              'Teléfono',
              _paciente!.telefono ?? '-',
            ),
            if (_paciente!.direccion != null && _paciente!.direccion!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                Icons.location_on_rounded,
                'Dirección',
                _paciente!.direccion!,
              ),
            ],
          ],
          const SizedBox(height: 20),
          const Text(
            'Doctor(a)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            Icons.medical_services_rounded,
            'Doctor',
            _doctor?.nombreDoctor ??
                (widget.historial.nombreDoctor ??
                    'Doctor #${widget.historial.idDoctor ?? '-'}'),
          ),
          if (_doctor?.especialidadNombre != null &&
              _doctor!.especialidadNombre!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.local_hospital_rounded,
              'Especialidad',
              _doctor!.especialidadNombre!,
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'Cita',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 16),
          if (widget.historial.fechaRegistro != null) ...[
            _buildInfoRow(
              Icons.calendar_today_rounded,
              'Fecha de registro',
              widget.historial.fechaRegistro!
                  .toLocal()
                  .toString()
                  .substring(0, 10),
            ),
            const SizedBox(height: 12),
          ],
          _buildInfoRow(
            Icons.description_rounded,
            'Motivo de la cita',
            _cita?.motivo ?? '-',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF9C27B0).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: const Color(0xFF9C27B0)),
        ),
        const SizedBox(width: 12),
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
              const SizedBox(height: 2),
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

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detalles Clínicos',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: diagnosticoController,
            decoration: const InputDecoration(
              labelText: 'Diagnóstico',
              prefixIcon: Icon(Icons.healing_rounded),
            ),
            enabled: canEdit,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: tratamientoController,
            decoration: const InputDecoration(
              labelText: 'Tratamiento',
              prefixIcon: Icon(Icons.medication_rounded),
            ),
            enabled: canEdit,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: observacionesController,
            decoration: const InputDecoration(
              labelText: 'Observaciones',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
            maxLines: 4,
            enabled: canEdit,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 900;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isWide ? 800 : double.infinity,
            ),
            child: ElevatedButton(
              onPressed: _guardar,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9C27B0),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                minimumSize: const Size(0, 48),
              ),
              child: const Text(
                'Guardar Diagnóstico',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
