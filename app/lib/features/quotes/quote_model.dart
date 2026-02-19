class QuoteShareLinkResponse {
  const QuoteShareLinkResponse({
    required this.id,
    required this.token,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String token;
  final String status;
  final String createdAt;

  factory QuoteShareLinkResponse.fromJson(Map<String, dynamic> json) {
    return QuoteShareLinkResponse(
      id: json['id'] as String,
      token: json['token'] as String,
      status: json['status'] as String,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}
