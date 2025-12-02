import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/doctor.dart';
import '../services/login_service.dart';
import '../models/especialidad.dart';
import '../models/usuario.dart';
import '../services/drawer_menu.dart';
import 'home_screen.dart';
import 'detalle_doctor_screen.dart';

class DoctoresScreen extends StatefulWidget {
  const DoctoresScreen({Key? key}) : super(key: key);

  @override
  State<DoctoresScreen> createState() => _DoctoresScreenState();
}

class _DoctoresScreenState extends State<DoctoresScreen>
    with SingleTickerProviderStateMixin {
  List<Doctor> doctores = [];
  List<Doctor> filteredDoctores = [];
  bool isLoading = true;
  List<Especialidad> especialidades = [];
  Especialidad? filtroEspecialidad;
  String searchText = '';
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    loadDoctores();
    loadEspecialidades();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadDoctores() async {
    setState(() => isLoading = true);
    try {
      final data = await ApiService.getDoctores();
      setState(() {
        doctores = data;
        filteredDoctores = data;
        isLoading = false;
      });
      _animationController.forward();
    } catch (e) {
      setState(() => isLoading = false);
      _showMessage('Error al cargar doctores', isError: true);
    }
  }

  Future<void> loadEspecialidades() async {
    try {
      final data = await ApiService.getEspecialidades();
      setState(() {
        especialidades = data;
      });
    } catch (_) {}
  }

  void _applyFilters() {
    List<Doctor> filtered = List.from(doctores);

    if (filtroEspecialidad != null) {
      filtered = filtered
          .where((d) => d.idEspecialidad == filtroEspecialidad!.idEspecialidad)
          .toList();
    }

    if (searchText.isNotEmpty) {
      final query = searchText.toLowerCase();
      filtered = filtered.where((d) {
        final nombre = d.nombreDoctor.toLowerCase();
        final especialidad = d.especialidadNombre?.toLowerCase() ?? '';
        return nombre.contains(query) || especialidad.contains(query);
      }).toList();
    }

    setState(() => filteredDoctores = filtered);
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFE57373) : const Color(0xFF66BB6A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _showFormDialog({Doctor? doctor}) async {
    final nombreController =
        TextEditingController(text: doctor?.nombreDoctor ?? '');
    Especialidad? selectedEspecialidad;

    if (doctor?.idEspecialidad != null) {
      for (final e in especialidades) {
        if (e.idEspecialidad == doctor!.idEspecialidad) {
          selectedEspecialidad = e;
          break;
        }
      }
    }

    final telefonoController =
        TextEditingController(text: doctor?.telefono ?? '');
    final correoController = TextEditingController(text: doctor?.correo ?? '');
    final usuarios = await ApiService.getUsuarios();
    final usuariosDoctor = usuarios
        .where((u) => u.rol.toLowerCase() == 'doctor')
        .toList();
    Usuario? selectedUsuario;
    if (doctor?.idUsuario != null) {
      for (final u in usuariosDoctor) {
        if (u.idUsuario == doctor!.idUsuario) {
          selectedUsuario = u;
          break;
        }
      }
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF667EEA).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  doctor == null ? Icons.add_rounded : Icons.edit_rounded,
                  color: const Color(0xFF667EEA),
                ),
              ),
              const SizedBox(width: 12),
              Text(doctor == null ? 'Nuevo Doctor' : 'Editar Doctor'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo',
                    prefixIcon: Icon(Icons.person_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Especialidad>(
                  value: selectedEspecialidad,
                  items: especialidades
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(e.nombre),
                        ),
                      )
                      .toList(),
                  decoration: const InputDecoration(
                    labelText: 'Especialidad',
                    prefixIcon: Icon(Icons.medical_services_rounded),
                  ),
                  onChanged: (v) =>
                      setDialogState(() => selectedEspecialidad = v),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: telefonoController,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono',
                    prefixIcon: Icon(Icons.phone_rounded),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: correoController,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.email_rounded),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Usuario>(
                  value: selectedUsuario,
                  items: usuariosDoctor
                      .map(
                        (u) => DropdownMenuItem<Usuario>(
                          value: u,
                          child: Text(u.usuario),
                        ),
                      )
                      .toList(),
                  decoration: const InputDecoration(
                    labelText: 'Usuario (vincular cuenta)',
                    prefixIcon: Icon(Icons.person_pin_rounded),
                    helperText: 'Opcional',
                  ),
                  onChanged: (v) => setDialogState(() => selectedUsuario = v),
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
                if (nombreController.text.isEmpty ||
                    selectedEspecialidad == null) {
                  _showMessage('Complete los campos obligatorios',
                      isError: true);
                  return;
                }

                final newDoctor = Doctor(
                  idDoctor: doctor?.idDoctor,
                  nombreDoctor: nombreController.text,
                  idEspecialidad: selectedEspecialidad!.idEspecialidad,
                  telefono: telefonoController.text,
                  correo: correoController.text,
                  idUsuario: selectedUsuario?.idUsuario,
                );

                final result = doctor == null
                    ? await ApiService.insertDoctor(newDoctor)
                    : await ApiService.updateDoctor(newDoctor);

                Navigator.pop(context);

                if (result['success']) {
                  _showMessage(result['message']);
                  loadDoctores();
                } else {
                  _showMessage(result['message'], isError: true);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667EEA),
              ),
              child: Text(doctor == null ? 'Guardar' : 'Actualizar'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteDoctor(Doctor doctor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFE57373).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.warning_rounded, color: Color(0xFFE57373)),
            ),
            const SizedBox(width: 12),
            const Text('Confirmar eliminación'),
          ],
        ),
        content: Text('¿Desea eliminar al Dr. ${doctor.nombreDoctor}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE57373)),
            onPressed: () async {
              Navigator.pop(context);
              final result = await ApiService.deleteDoctor(doctor.idDoctor!);
              _showMessage(result['message'],
                  isError: result['success'] != true);
              if (result['success']) loadDoctores();
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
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
                  ? const Center(child: CircularProgressIndicator())
                  : _buildContent(isWideScreen, isMediumScreen),
            ),
          ],
        ),
      ),
      floatingActionButton: LoginService.isRecepcionista
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showFormDialog(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nuevo Doctor'),
              backgroundColor: const Color(0xFF667EEA),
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
                color: const Color(0xFF667EEA).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.medical_services_rounded,
                color: Color(0xFF667EEA),
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Doctores',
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
              color: const Color(0xFF667EEA).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.people_rounded,
                    size: 18, color: Color(0xFF667EEA)),
                const SizedBox(width: 6),
                Text(
                  '${filteredDoctores.length}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF667EEA),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isWide, bool isMedium) {
    return RefreshIndicator(
      onRefresh: loadDoctores,
      color: const Color(0xFF667EEA),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints:
                BoxConstraints(maxWidth: isWide ? 1400 : double.infinity),
            child: Padding(
              padding: EdgeInsets.all(isWide ? 32 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFilters(isWide, isMedium),
                  const SizedBox(height: 24),
                  if (doctores.isEmpty)
                    _buildEmptyState()
                  else if (filteredDoctores.isEmpty)
                    _buildNoResultsState()
                  else
                    _buildDoctoresList(isWide, isMedium),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(bool isWide, bool isMedium) {
    return FadeTransition(
      opacity: _animationController,
      child: Container(
        padding: const EdgeInsets.all(20),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF667EEA).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.filter_list_rounded,
                    color: Color(0xFF667EEA),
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
                      filtroEspecialidad = null;
                      searchText = '';
                      _applyFilters();
                    });
                  },
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  label: const Text('Limpiar'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: isWide ? 300 : (isMedium ? 250 : double.infinity),
                  child: DropdownButtonFormField<Especialidad?>(
                    value: filtroEspecialidad,
                    decoration: InputDecoration(
                      labelText: 'Especialidad',
                      prefixIcon: const Icon(Icons.medical_services_rounded, size: 20),
                      filled: true,
                      fillColor: const Color(0xFFF5F7FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    items: [
                      const DropdownMenuItem<Especialidad?>(
                        value: null,
                        child: Text('Todas las especialidades'),
                      ),
                      ...especialidades.map((e) => DropdownMenuItem<Especialidad?>(
                            value: e,
                            child: Text(e.nombre),
                          ))
                    ],
                    onChanged: (v) {
                      setState(() {
                        filtroEspecialidad = v;
                        _applyFilters();
                      });
                    },
                  ),
                ),
                SizedBox(
                  width: isWide ? 400 : double.infinity,
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Buscar doctor',
                      hintText: 'Nombre o especialidad',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      filled: true,
                      fillColor: const Color(0xFFF5F7FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onChanged: (v) {
                      setState(() {
                        searchText = v.trim();
                        _applyFilters();
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctoresList(bool isWide, bool isMedium) {
    final crossAxisCount = isWide ? 3 : (isMedium ? 2 : 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lista de Doctores',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: isWide ? 1.1 : (isMedium ? 1.0 : 1.3),
          ),
          itemCount: filteredDoctores.length,
          itemBuilder: (context, index) {
            return _buildDoctorCard(filteredDoctores[index], index);
          },
        ),
      ],
    );
  }

  Widget _buildDoctorCard(Doctor doctor, int index) {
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
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetalleDoctorScreen(doctor: doctor),
                ),
              );
              if (result == true) loadDoctores();
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF667EEA).withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const Spacer(),
                      if (!LoginService.isRecepcionista)
                        PopupMenuButton(
                          icon: const Icon(Icons.more_vert_rounded,
                              color: Color(0xFF94A3B8)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_rounded, size: 20),
                                  SizedBox(width: 8),
                                  Text('Editar'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_rounded,
                                      size: 20, color: Color(0xFFE57373)),
                                  SizedBox(width: 8),
                                  Text('Eliminar',
                                      style: TextStyle(color: Color(0xFFE57373))),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showFormDialog(doctor: doctor);
                            } else if (value == 'delete') {
                              _deleteDoctor(doctor);
                            }
                          },
                        ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    doctor.nombreDoctor,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF667EEA).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          doctor.especialidadNombre ?? 'Sin especialidad',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF667EEA),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (doctor.telefono != null && doctor.telefono!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.phone_rounded,
                            size: 14, color: Color(0xFF64748B)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            doctor.telefono!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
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
              Icons.medical_services_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No hay doctores registrados',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Comienza agregando tu primer doctor',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(40),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No se encontraron doctores',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}
