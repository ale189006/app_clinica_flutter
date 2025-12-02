class Doctor {
  final int? idDoctor;
  final String nombreDoctor;
  final int? idEspecialidad;
  final String? especialidadNombre;
  final String? telefono;
  final String? correo;
  final int? idUsuario;

  Doctor({
    this.idDoctor,
    required this.nombreDoctor,
    this.idEspecialidad,
    this.especialidadNombre,
    this.telefono,
    this.correo,
    this.idUsuario,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      idDoctor: json['id_doctor'] == null
          ? null
          : int.tryParse(json['id_doctor'].toString()),
      nombreDoctor: json['nombre_doctor']?.toString() ?? json['nombre']?.toString() ?? '',
      idEspecialidad: json['id_especialidad'] == null
          ? null
          : int.tryParse(json['id_especialidad'].toString()),
      especialidadNombre: json['especialidad']?.toString(),
      telefono: json['telefono']?.toString(),
      correo: json['correo']?.toString(),
      idUsuario: json['id_usuario'] == null
          ? null
          : int.tryParse(json['id_usuario'].toString()),
    );
  }

  Map<String, String> toForm() {
    return {
      if (idDoctor != null) 'id_doctor': idDoctor.toString(),
      'nombre_doctor': nombreDoctor,
      if (idEspecialidad != null) 'id_especialidad': idEspecialidad.toString(),
      'telefono': telefono ?? '',
      'correo': correo ?? '',
      if (idUsuario != null) 'id_usuario': idUsuario.toString(),
    };
  }
}