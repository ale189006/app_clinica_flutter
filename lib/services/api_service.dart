import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/doctor.dart';
import '../models/paciente.dart';
import '../models/cita.dart';
import '../models/especialidad.dart';
import '../models/estado_cita.dart';
import '../models/historial.dart';
import '../models/usuario.dart';

class ApiService {
  static const String baseUrl = 'http://localhost/clinica_api';

  static String _stripBom(String s) {
    if (s.isNotEmpty && s.codeUnitAt(0) == 0xFEFF) return s.substring(1);
    return s;
  }

  // GET
  static Future<dynamic> _getJson(String path) async {
    try {
      final r = await http
          .get(Uri.parse('$baseUrl/$path'))
          .timeout(const Duration(seconds: 12));

      if (r.statusCode == 200) return jsonDecode(_stripBom(r.body));

      throw Exception('HTTP ${r.statusCode}');
    } catch (e) {
      throw Exception('Network');
    }
  }

  // POST
  static Future<Map<String, dynamic>> _postForm(
      String path, Map<String, String> body) async {
    try {
      final r = await http
          .post(Uri.parse('$baseUrl/$path'), body: body)
          .timeout(const Duration(seconds: 12));

      if (r.statusCode == 200) {
        final j = jsonDecode(_stripBom(r.body));
        if (j is Map<String, dynamic>) return j;
        return {'success': true, 'message': 'OK', 'data': j};
      }

      return {'success': false, 'message': 'HTTP ${r.statusCode}'};
    } catch (e) {
      return {'success': false, 'message': 'Conexión o CORS'};
    }
  }

  // ---------------------------------------------------
  // LOGIN (correo + password)
  // ---------------------------------------------------
  static Future<Map<String, dynamic>> login(
      String correo, String password) async {
    return _postForm('login/login.php', {
      'correo': correo,
      'password': password,
    });
  }

  // ---------------------------------------------------
  // ESPECIALIDADES
  // ---------------------------------------------------
  static Future<List<Especialidad>> getEspecialidades() async {
    final j = await _getJson('especialidades/listar.php');
    final list = (j is Map && j['data'] is List) ? j['data'] : j;

    return List<Especialidad>.from(
      (list as List).map((e) => Especialidad.fromJson(e)),
    );
  }

  static Future<Map<String, dynamic>> insertEspecialidad(Especialidad e) async {
    return _postForm('especialidades/insertar.php', e.toForm());
  }

  static Future<Map<String, dynamic>> updateEspecialidad(Especialidad e) async {
    return _postForm('especialidades/actualizar.php', e.toForm());
  }

  static Future<Map<String, dynamic>> deleteEspecialidad(int id) async {
    return _postForm('especialidades/eliminar.php', {'id_especialidad': id.toString()});
  }

  // ---------------------------------------------------
  // DOCTORES
  // ---------------------------------------------------
  static Future<List<Doctor>> getDoctores() async {
    final j = await _getJson('doctores/listar.php');
    final list = (j is Map && j['data'] is List) ? j['data'] : j;

    return List<Doctor>.from(
      (list as List).map((e) => Doctor.fromJson(e)),
    );
  }

  static Future<Map<String, dynamic>> insertDoctor(Doctor d) async {
    return _postForm('doctores/insertar.php', d.toForm());
  }

  static Future<Map<String, dynamic>> updateDoctor(Doctor d) async {
    return _postForm('doctores/editar.php', d.toForm());
  }

  static Future<Map<String, dynamic>> deleteDoctor(int id) async {
    return _postForm('doctores/eliminar.php', {'id_doctor': id.toString()});
  }

  // ---------------------------------------------------
  // PACIENTES
  // ---------------------------------------------------
  static Future<List<Paciente>> getPacientes() async {
    final j = await _getJson('pacientes/listar.php');
    final list = (j is Map && j['data'] is List) ? j['data'] : j;

    return List<Paciente>.from(
      (list as List).map((e) => Paciente.fromJson(e)),
    );
  }

  static Future<List<Paciente>> getPacientesPorDoctor(int idDoctor) async {
    final j = await _getJson(
        'pacientes/listar_por_doctor.php?id_doctor=$idDoctor');

    final list = (j is Map && j['data'] is List) ? j['data'] : j;

    return List<Paciente>.from(
      (list as List).map((e) => Paciente.fromJson(e)),
    );
  }

  static Future<Map<String, dynamic>> insertPaciente(Paciente p) async {
    return _postForm('pacientes/insertar.php', p.toForm());
  }

  static Future<Map<String, dynamic>> updatePaciente(Paciente p) async {
    return _postForm('pacientes/editar.php', p.toForm());
  }

  static Future<Map<String, dynamic>> deletePaciente(int id) async {
    return _postForm('pacientes/eliminar.php', {'id_paciente': id.toString()});
  }

  // ---------------------------------------------------
  // CITAS
  // ---------------------------------------------------
  static Future<List<Cita>> getCitas() async {
    final j = await _getJson('citas/listar.php');
    final list = (j is Map && j['data'] is List) ? j['data'] : j;

    return List<Cita>.from(
      (list as List).map((e) => Cita.fromJson(e)),
    );
  }

  static Future<List<Cita>> getCitasDeDoctor(int idDoctor) async {
    final j =
        await _getJson('citas/listar.php?id_doctor=$idDoctor');

    final list = (j is Map && j['data'] is List) ? j['data'] : j;

    return List<Cita>.from(
      (list as List).map((e) => Cita.fromJson(e)),
    );
  }

  static Future<Map<String, dynamic>> insertCita(Cita c) async {
    return _postForm('citas/insertar.php', c.toForm());
  }

  static Future<Map<String, dynamic>> updateCita(Cita c) async {
    return _postForm('citas/editar.php', c.toForm());
  }

  static Future<Map<String, dynamic>> updateEstadoCita(
      int id, int idEstado) async {
    return _postForm('citas/actualizar_estado.php', {
      'id_cita': id.toString(),
      'id_estado': idEstado.toString(),
    });
  }

  static Future<Map<String, dynamic>> deleteCita(int id) async {
    return _postForm('citas/eliminar.php', {'id_cita': id.toString()});
  }

  // ---------------------------------------------------
  // REPORTES
  // ---------------------------------------------------
  static Future<Map<String, dynamic>> getResumenGeneral() async {
    final j = await _getJson('reportes/resumen_general.php');
    return j is Map<String, dynamic> ? j : {'success': true, 'data': j};
  }

  static Future<List<dynamic>> getCitasPorDoctor() async {
    final j = await _getJson('reportes/citas_por_doctor.php');
    return (j is Map && j['data'] is List)
        ? List.from(j['data'])
        : List.from(j);
  }

  // ---------------------------------------------------
  // ESTADOS DE CITA
  // ---------------------------------------------------
  static Future<List<EstadoCita>> getEstadosCita() async {
    final j = await _getJson('citas/estados.php');
    final list = (j is Map && j['data'] is List) ? j['data'] : j;
    return List<EstadoCita>.from(
      (list as List).map((e) => EstadoCita.fromJson(e)),
    );
  }

  // ---------------------------------------------------
  // HISTORIAL CLÍNICO
  // ---------------------------------------------------
  static Future<List<HistorialClinico>> getHistoriales() async {
    final j = await _getJson('historial/listar.php');
    final list = (j is Map && j['data'] is List) ? j['data'] : j;
    return List<HistorialClinico>.from(
      (list as List).map((e) => HistorialClinico.fromJson(e)),
    );
  }

  static Future<List<HistorialClinico>> getHistorialesPorPaciente(int idPaciente) async {
    final j = await _getJson('historial/por_paciente.php?id_paciente=$idPaciente');
    final list = (j is Map && j['data'] is List) ? j['data'] : j;
    return List<HistorialClinico>.from(
      (list as List).map((e) => HistorialClinico.fromJson(e)),
    );
  }

  static Future<List<HistorialClinico>> getHistorialesPorDoctor(int idDoctor) async {
    final j = await _getJson('historial/por_doctor.php?id_doctor=$idDoctor');
    final list = (j is Map && j['data'] is List) ? j['data'] : j;
    return List<HistorialClinico>.from(
      (list as List).map((e) => HistorialClinico.fromJson(e)),
    );
  }

  static Future<Map<String, dynamic>> insertHistorial(HistorialClinico h) async {
    return _postForm('historial/insertar.php', h.toForm());
  }

  // ---------------------------------------------------
  // USUARIOS (gestión por Admin)
  // ---------------------------------------------------
  static Future<List<Usuario>> getUsuarios() async {
    final j = await _getJson('usuarios/listar.php');
    final list = (j is Map && j['data'] is List) ? j['data'] : j;
    return List<Usuario>.from(
      (list as List).map((e) => Usuario.fromJson(e)),
    );
  }

  static Future<Map<String, dynamic>> insertUsuario(Map<String, String> body) async {
    return _postForm('usuarios/insertar.php', body);
  }

  static Future<Map<String, dynamic>> updateUsuario(Map<String, String> body) async {
    return _postForm('usuarios/editar.php', body);
  }

  static Future<Map<String, dynamic>> deleteUsuario(int idUsuario) async {
    return _postForm('usuarios/eliminar.php', {'id_usuario': idUsuario.toString()});
  }
}
