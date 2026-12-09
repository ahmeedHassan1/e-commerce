import 'package:equatable/equatable.dart';

class WorkspaceCategory extends Equatable {
  const WorkspaceCategory({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object> get props => [id, name];
}
