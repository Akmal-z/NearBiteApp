class Database {}

Future<String> getDatabasesPath() async => "";

Future<Database> openDatabase(
  String path, {
  int? version,
  Function? onCreate,
}) async {
  return Database();
}

class ConflictAlgorithm {
  static const replace = null;
}