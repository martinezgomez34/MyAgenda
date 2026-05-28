class UserEntity {
  final String token;
  final String tipoToken;

  UserEntity({
    required this.token,
    required this.tipoToken,
  });

  // Aquí podríamos agregar reglas de negocio puras en el futuro
  bool get hasValidToken => token.isNotEmpty;
}