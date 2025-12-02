class EstadoCita {
  final int idEstado;
  final String estado;

  EstadoCita({required this.idEstado, required this.estado});

  factory EstadoCita.fromJson(Map<String, dynamic> json) {
    return EstadoCita(
      idEstado: int.parse(json['id_estado'].toString()),
      estado: json['estado'].toString(),
    );
  }
}