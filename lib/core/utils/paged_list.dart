import 'package:equatable/equatable.dart';

/// Một trang dữ liệu từ API (`PagedResult<T>` ở backend).
class PagedList<T> extends Equatable {
  const PagedList({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
  });

  factory PagedList.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>) fromJson) {
    return PagedList(
      items: (json['items'] as List<dynamic>).cast<Map<String, dynamic>>().map(fromJson).toList(),
      page: json['page'] as int,
      pageSize: json['pageSize'] as int,
      totalCount: json['totalCount'] as int,
    );
  }

  final List<T> items;
  final int page;
  final int pageSize;
  final int totalCount;

  bool get hasNextPage => page * pageSize < totalCount;

  @override
  List<Object?> get props => [items, page, pageSize, totalCount];
}
