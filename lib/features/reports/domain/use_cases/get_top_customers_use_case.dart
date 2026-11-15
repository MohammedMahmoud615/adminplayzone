import 'package:adminplayzone/features/reports/domain/entities/top_customer_entity.dart';
import 'package:adminplayzone/features/reports/domain/repositories/reports_repository.dart';

class GetTopCustomersUseCase {
  final ReportsRepository reportsRepository;

  GetTopCustomersUseCase({required this.reportsRepository});
  Future<List<TopCustomerEntity>> call({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    return await reportsRepository.getTopCustomers(
      startDate: startDate,
      endDate: endDate,
    );
  }
}
