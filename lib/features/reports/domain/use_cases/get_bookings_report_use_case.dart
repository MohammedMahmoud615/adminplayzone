import 'package:adminplayzone/features/reports/domain/entities/booking_report_entity.dart';
import 'package:adminplayzone/features/reports/domain/repositories/reports_repository.dart';

class GetBookingsReportUseCase {
  final ReportsRepository reportsRepository;

  GetBookingsReportUseCase({required this.reportsRepository});

  Future<List<BookingReportEntity>> call({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    return await reportsRepository.getBookingsReport(
      startDate: startDate,
      endDate: endDate,
    );
  }
}
