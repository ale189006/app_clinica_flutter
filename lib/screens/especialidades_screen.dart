import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/login_service.dart';
import '../models/especialidad.dart';
import '../services/drawer_menu.dart';

class EspecialidadesScreen extends StatefulWidget {
  const EspecialidadesScreen({Key? key}) : super(key: key);

  @override
  State<EspecialidadesScreen> createState() => _EspecialidadesScreenState();
}

class _EspecialidadesScreenState extends State<EspecialidadesScreen>
    with SingleTickerProviderStateMixin {
  List<Especialidad> especialidades = [];
  List<Especialidad> filteredEspecialidades = [];
  bool isLoading = true;
  String searchText = '';
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    loadEspecialidades();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadEspecialidades() async {
    setState(() => isLoading = true);
    try {
      final data = await ApiService.getEspecialidades();
      setState(() {
        especialidades = data;
        filteredEspecialidades = data;
        isLoading = false;
      });
      _animationController.forward();
    } catch (e) {
      setState(() => isLoading = false);
      _showMessage('Error al cargar especialidades', isError: true);
    }
  }

  void _applyFilters() {
    List<Especialidad> filtered = List.from(especialidades);

    if (searchText.isNotEmpty) {
      final query = searchText.toLowerCase();
      filtered = filtered.where((e) {
        final nombre = e.nombre.toLowerCase();
        return nombre.contains(query);
      }).toList();
    }

    setState(() => filteredEspecialidades = filtered);
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? const Color(0xFFE57373) : const Color(0xFF66BB6A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showFormDialog({Especialidad? especialidad}) {
    final nombreController =
        TextEditingController(text: especialidad?.nombre ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B6B).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                especialidad == null ? Icons.add_rounded : Icons.edit_rounded,
                color: const Color(0xFFFF6B6B),
              ),
            ),
            const SizedBox(width: 12),
            Text(especialidad == null
                ? 'Nueva Especialidad'
                : 'Editar Especialidad'),
          ],
        ),
        content: TextField(
          controller: nombreController,
          decoration: const InputDecoration(
            labelText: 'Nombre de la especialidad',
            prefixIcon: Icon(Icons.medical_services_rounded),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nombreController.text.isEmpty) {
                _showMessage('Complete el campo', isError: true);
                return;
              }

              final newEspecialidad = Especialidad(
                idEspecialidad: especialidad?.idEspecialidad ?? 0,
                nombre: nombreController.text,
              );

              final result = especialidad == null
                  ? await ApiService.insertEspecialidad(newEspecialidad)
                  : await ApiService.updateEspecialidad(newEspecialidad);

              Navigator.pop(context);

              if (result['success']) {
                _showMessage(result['message'] ?? 'Guardado correctamente');
                loadEspecialidades();
              } else {
                _showMessage(result['message'] ?? 'Error', isError: true);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B6B),
            ),
            child: Text(especialidad == null ? 'Guardar' : 'Actualizar'),
          ),
        ],
      ),
    );
  }

  void _deleteEspecialidad(Especialidad especialidad) {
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
              child:
                  const Icon(Icons.warning_rounded, color: Color(0xFFE57373)),
            ),
            const SizedBox(width: 12),
            const Text('Confirmar eliminación'),
          ],
        ),
        content: Text('¿Desea eliminar la especialidad "${especialidad.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE57373)),
            onPressed: () async {
              Navigator.pop(context);
              final result = await ApiService.deleteEspecialidad(
                  especialidad.idEspecialidad);
              _showMessage(result['message'] ?? 'Acción realizada',
                  isError: result['success'] != true);
              if (result['success']) loadEspecialidades();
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
              label: const Text('Nueva Especialidad'),
              backgroundColor: const Color(0xFFFF6B6B),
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
              color: const Color(0xFFFF6B6B).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.category_rounded,
              color: Color(0xFFFF6B6B),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Especialidades',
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
              color: const Color(0xFFFF6B6B).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.folder_rounded,
                    size: 18, color: Color(0xFFFF6B6B)),
                const SizedBox(width: 6),
                Text(
                  '${filteredEspecialidades.length}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF6B6B),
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
      onRefresh: loadEspecialidades,
      color: const Color(0xFFFF6B6B),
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
                  _buildSearchBar(isWide, isMedium),
                  const SizedBox(height: 24),
                  if (especialidades.isEmpty)
                    _buildEmptyState()
                  else if (filteredEspecialidades.isEmpty)
                    _buildNoResultsState()
                  else
                    _buildEspecialidadesList(isWide, isMedium),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isWide, bool isMedium) {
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
                    color: const Color(0xFFFF6B6B).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFFFF6B6B),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Buscar Especialidad',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const Spacer(),
                if (searchText.isNotEmpty)
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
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
            TextField(
              decoration: InputDecoration(
                hintText: 'Buscar por nombre',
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
          ],
        ),
      ),
    );
  }

  Widget _buildEspecialidadesList(bool isWide, bool isMedium) {
    final crossAxisCount = isWide ? 4 : (isMedium ? 3 : 2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lista de Especialidades',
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
            childAspectRatio: 1.8,
          ),
          itemCount: filteredEspecialidades.length,
          itemBuilder: (context, index) {
            return _buildEspecialidadCard(filteredEspecialidades[index], index);
          },
        ),
      ],
    );
  }

  Widget _buildEspecialidadCard(Especialidad especialidad, int index) {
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
            onTap: () => _showFormDialog(especialidad: especialidad),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF6B6B).withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.medical_services_rounded,
                          color: Colors.white,
                          size: 24,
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
                                      style:
                                          TextStyle(color: Color(0xFFE57373))),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showFormDialog(especialidad: especialidad);
                            } else if (value == 'delete') {
                              _deleteEspecialidad(especialidad);
                            }
                          },
                        ),
                    ],
                  ),
                  Text(
                    especialidad.nombre,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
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
              Icons.category_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No hay especialidades registradas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Comienza agregando tu primera especialidad',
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
              'No se encontraron especialidades',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}