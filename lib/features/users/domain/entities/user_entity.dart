class UserEntity {
  final String token;
  final String tipoToken;
  final String? nombre;

  UserEntity({
    required this.token,
    required this.tipoToken,
    this.nombre,
  });

  // Aquí podríamos agregar reglas de negocio puras en el futuro
  bool get hasValidToken => token.isNotEmpty;
}