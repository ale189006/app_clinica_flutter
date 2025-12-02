class Cita {
  final int? idCita;
  final int idPaciente;
  final int idDoctor;
  final DateTime fecha;
  final String hora;
  final String? motivo;
  final int idEstado;
  final String? estado;

  Cita({
    this.idCita,
    required this.idPaciente,
    required this.idDoctor,
    required this.fecha,
    required this.hora,
    this.motivo,
    this.idEstado = 1,
    this.estado,
  });

  factory Cita.fromJson(Map<String, dynamic> json) {
    return Cita(
      idCita: json['id_cita'] == null
          ? null
          : int.tryParse(json['id_cita'].toString()),
      idPaciente: int.parse(json['id_paciente'].toString()),
      idDoctor: int.parse(json['id_doctor'].toString()),
      fecha: DateTime.parse(json['fecha'].toString()),
      hora: json['hora'].toString(),
      motivo: json['motivo'],
      idEstado: int.tryParse(json['id_estado']?.toString() ?? '') ?? 1,
      estado: json['estado']?.toString(),
    );
  }

  Map<String, String> toForm() {
    return {
      if (idCita != null) 'id_cita': idCita.toString(),
      'id_paciente': idPaciente.toString(),
      'id_doctor': idDoctor.toString(),
      'fecha': fecha.toIso8601String().substring(0, 10),
      'hora': hora,
      'motivo': motivo ?? '',
      'id_estado': idEstado.toString(),
    };
  }
}