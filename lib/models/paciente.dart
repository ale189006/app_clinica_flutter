class Paciente {
  final int? idPaciente;
  final String dni;
  final String nombres;
  final String apellidos;
  final int? edad;
  final String? telefono;
  final String? direccion;

  Paciente({
    this.idPaciente,
    required this.dni,
    required this.nombres,
    required this.apellidos,
    this.edad,
    this.telefono,
    this.direccion,
  });

  factory Paciente.fromJson(Map<String, dynamic> json) {
    return Paciente(
      idPaciente: json['id_paciente'] == null
          ? null
          : int.tryParse(json['id_paciente'].toString()),
      dni: json['dni']?.toString() ?? '',
      nombres: json['nombres']?.toString() ?? json['nombre']?.toString() ?? '',
      apellidos: json['apellidos']?.toString() ?? '',
      edad: json['edad'] == null
          ? null
          : int.tryParse(json['edad'].toString()),
      telefono: json['telefono']?.toString(),
      direccion: json['direccion']?.toString(),
    );
  }

  Map<String, String> toForm() {
    return {
      if (idPaciente != null) 'id_paciente': idPaciente.toString(),
      'dni': dni,
      'nombres': nombres,
      'apellidos': apellidos,
      'edad': edad?.toString() ?? '',
      'telefono': telefono ?? '',
      'direccion': direccion ?? '',
    };
  }
}