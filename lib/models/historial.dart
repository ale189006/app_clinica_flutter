class HistorialClinico {
  final int? idHistorial;
  final int idCita;
  final String? diagnostico;
  final String? tratamiento;
  final String? observaciones;
  final DateTime? fechaRegistro;

  // Datos relacionados (opcionales)
  final int? idPaciente;
  final String? nombrePaciente;
  final int? idDoctor;
  final String? nombreDoctor;

  HistorialClinico({
    this.idHistorial,
    required this.idCita,
    this.diagnostico,
    this.tratamiento,
    this.observaciones,
    this.fechaRegistro,
    this.idPaciente,
    this.nombrePaciente,
    this.idDoctor,
    this.nombreDoctor,
  });

  factory HistorialClinico.fromJson(Map<String, dynamic> json) {
    return HistorialClinico(
      idHistorial: json['id_historial'] == null
          ? null
          : int.tryParse(json['id_historial'].toString()),
      idCita: int.parse(json['id_cita'].toString()),
      diagnostico: json['diagnostico']?.toString(),
      tratamiento: json['tratamiento']?.toString(),
      observaciones: json['observaciones']?.toString(),
      fechaRegistro: json['fecha_registro'] == null
          ? null
          : DateTime.tryParse(json['fecha_registro'].toString()),
      idPaciente: json['id_paciente'] == null
          ? null
          : int.tryParse(json['id_paciente'].toString()),
      nombrePaciente: json['paciente']?.toString() ?? json['nombres']?.toString(),
      idDoctor: json['id_doctor'] == null
          ? null
          : int.tryParse(json['id_doctor'].toString()),
      nombreDoctor: json['doctor']?.toString() ?? json['nombre_doctor']?.toString(),
    );
  }

  Map<String, String> toForm() {
    return {
      if (idHistorial != null) 'id_historial': idHistorial.toString(),
      'id_cita': idCita.toString(),
      if (idDoctor != null) 'id_doctor': idDoctor.toString(),
      'diagnostico': diagnostico ?? '',
      'tratamiento': tratamiento ?? '',
      'observaciones': observaciones ?? '',
    };
  }
}