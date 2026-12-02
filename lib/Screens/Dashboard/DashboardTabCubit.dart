import 'package:flutter_bloc/flutter_bloc.dart';

/// Sirf itna kaam: batata hai ke abhi kaunsa dashboard tab active hai.
/// Har tab ka apna bloc (Home/Order/Customer) is cubit ko sunta hai aur
/// jab uska number aaye to khud ko silently refresh kar leta hai.
class DashboardTabCubit extends Cubit<int> {
  DashboardTabCubit() : super(0);

  void selectTab(int index) => emit(index);
}