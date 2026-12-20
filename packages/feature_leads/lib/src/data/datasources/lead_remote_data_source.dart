import 'package:dio/dio.dart';

import '../../domain/entities/lead.dart';

class RemoteLeadPage {
  const RemoteLeadPage(this.items, this.hasMore);
  final List<Lead> items;
  final bool hasMore;
}

class LeadRemoteDataSource {
  const LeadRemoteDataSource(this._dio);
  final Dio _dio;

  Future<RemoteLeadPage> getLeads({
    required int page,
    required String query,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/leads',
      queryParameters: {'page': page, 'q': query},
    );
    final data = response.data!;
    return RemoteLeadPage(
      (data['items'] as List)
          .map((item) => Lead.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      data['hasMore'] as bool? ?? false,
    );
  }

  Future<Lead> createLead(Map<String, dynamic> payload) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/leads',
      data: payload,
    );
    return Lead.fromJson(response.data!);
  }

  Future<Lead> updateLead(Lead lead) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/leads/${lead.id}',
      data: lead.toJson(),
    );
    return Lead.fromJson(response.data!);
  }
}
