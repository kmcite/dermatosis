import 'package:dermatosis/models/imagery.dart';
import 'package:dermatosis/repositories/imageries_repository.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

final imageriesProvider = ChangeNotifierProvider<ImageriesProvider>(create: 
  (context) => ImageriesProvider(context.read<ImageriesRepository>()),
);

class ImageriesProvider with ChangeNotifier {
  final ImageriesRepository imageriesRepository;
  ImageriesProvider(this.imageriesRepository) {
    refresh();
  }
  var imageries = <Imagery>[];

  void refresh() {
    imageries = imageriesRepository.getAll();
    notifyListeners();
  }

  Future<void> put(Imagery imagery) async {
    await imageriesRepository.put(imagery);
    refresh();
  }

  Future<void> remove(String id) async {
    await imageriesRepository.remove(id);
    refresh();
  }

  Future<void> pickAndSave() async {
    final pickedFiles = await FilePicker.pickFiles();
    final pickedPath = pickedFiles.isEmpty ? null : pickedFiles.first.path;

    if (pickedPath != null) {
      await put(Imagery()..path = pickedPath);
    }
    // return null;
  }
}
