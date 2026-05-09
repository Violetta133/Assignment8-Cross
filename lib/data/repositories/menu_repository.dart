import '../../data/mock_data.dart';
import '../../models/menu_item.dart';

abstract class MenuRepository {
  Future<List<MenuItem>> findAll();
  MenuItem? findById(String id);
}

class MockMenuRepository implements MenuRepository {
  const MockMenuRepository();

  @override
  Future<List<MenuItem>> findAll() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return kAllMenu;
  }

  @override
  MenuItem? findById(String id) {
    try {
      return kAllMenu.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }
}
