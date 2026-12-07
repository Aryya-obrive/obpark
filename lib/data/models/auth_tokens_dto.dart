class AuthTokensDto {
  final String accessToken;
  final String? refreshToken;
  final String? userId;

  AuthTokensDto({
    required this.accessToken,
    this.refreshToken,
    this.userId,
  });

  factory AuthTokensDto.fromJson(Map<String, dynamic> json) {
    final userObj = json['user'];
    final uId = userObj != null ? (userObj['id'] ?? userObj['_id']) : json['userId'];
    return AuthTokensDto(
      accessToken: json['accessToken'] ?? json['access-token'] ?? '',
      refreshToken: json['refreshToken'] ?? json['refresh-token'],
      userId: uId?.toString(),
    );
  }
}
