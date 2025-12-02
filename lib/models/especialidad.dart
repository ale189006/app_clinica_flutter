class Especialidad {
  final int idEspecialidad;
  final String nombre;

  Especialidad({required this.idEspecialidad, required this.nombre});

  factory Especialidad.fromJson(Map<String, dynamic> json) {
    return Especialidad(
      idEspecialidad: int.parse(json['id_especialidad'].toString()),
      nombre: json['especialidad'].toString(),
    );
  }

  Map<String, String> toForm() {
    return {
      'id_especialidad': idEspecialidad.toString(),
      'especialidad': nombre,
    };
  }
}