class Tarefa {
  final String id;
  final String ownerId;
  final String titulo;
  final bool concluida;
  final String? caminhoFotoLocal;

  const Tarefa({
    required this.id,
    required this.ownerId,
    required this.titulo,
    this.concluida = false,
    this.caminhoFotoLocal,
  });

  Tarefa copyWith({
    String? id,
    String? ownerId,
    String? titulo,
    bool? concluida,
    String? caminhoFotoLocal,
  }) {
    return Tarefa(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      titulo: titulo ?? this.titulo,
      concluida: concluida ?? this.concluida,
      caminhoFotoLocal: caminhoFotoLocal ?? this.caminhoFotoLocal,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'titulo': titulo,
      'concluida': concluida,
      'caminhoFotoLocal': caminhoFotoLocal,
    };
  }

  factory Tarefa.fromMap(String id, Map<String, dynamic> map) {
    return Tarefa(
      id: id,
      ownerId: (map['ownerId'] ?? '') as String,
      titulo: (map['titulo'] ?? '') as String,
      concluida: (map['concluida'] ?? false) as bool,
      caminhoFotoLocal: map['caminhoFotoLocal'] as String?,
    );
  }
}
