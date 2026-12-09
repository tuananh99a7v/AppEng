import 'package:equatable/equatable.dart';

class Paginated<T> extends Equatable {
  const Paginated({required this.items, required this.total, required this.skip});

  final List<T> items;
  final int total;
  final int skip;

  bool get hasMore => skip + items.length < total;

  @override
  List<Object?> get props => [items, total, skip];
}
