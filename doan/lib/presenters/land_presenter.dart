import 'package:doan/models/land.dart';

class LandPresenter {
  List<Land> fetchLandList() {
    // Dữ liệu mẫu
    return [
      Land(name: 'Vùng A', area: 1200.5, forestType: 'Rừng thường xanh'),
      Land(name: 'Vùng B', area: 850.3, forestType: 'Rừng ngập mặn'),
      Land(name: 'Vùng C', area: 930.0, forestType: 'Rừng lá kim'),
    ];
  }
}
