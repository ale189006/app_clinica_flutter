class Usuario {
  final int idUsuario;
  final String usuario;
  final String? correo;
  final int idRol;
  final String rol;
  final int? idDoctor;

  Usuario({
    required this.idUsuario,
    required this.usuario,
    this.correo,
    required this.idRol,
    required this.rol,
    this.idDoctor,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      idUsuario: int.parse(json['id_usuario'].toString()),
      usuario: json['usuario'].toString(),
      correo: json['correo']?.toString(),
      idRol: int.parse(json['id_rol'].toString()),
      rol: json['rol']?.toString() ?? '',
      idDoctor: json['id_doctor'] == null
          ? null
          : int.tryParse(json['id_doctor'].toString()),
    );
  }
}