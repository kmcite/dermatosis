import 'package:dermatosis/models/imagery.dart';
import 'package:dermatosis/services/store.dart';
import 'package:provider/provider.dart';

final imageriesRepositoryProvider = Provider<ImageriesRepository>(create: 
  (context) => ImageriesRepository(context.read<StoreService>()),
);

class ImageriesRepository {
  final StoreService storeService;
  const ImageriesRepository(this.storeService);

  List<Imagery> getAll() => storeService.getAll<Imagery>();

  Future<void> put(Imagery imagery) {
    return storeService.put(imagery);
  }

  Future<void> remove(String id) {
    return storeService.remove<Imagery>(id);
  }
}
