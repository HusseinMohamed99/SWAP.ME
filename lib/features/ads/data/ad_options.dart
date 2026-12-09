import 'dart:math' as math;

/// Phase B ad metadata options: Egyptian city, item condition and
/// cash-difference terms, plus the pure helpers around them.
///
/// Stored values are stable English ids (`cairo`, `used_good`,
/// `cash_allowed`); labels are bilingual data here for cities and
/// ARB strings for condition/cash in the UI. An empty stored value
/// means a legacy ad published before phase B — the UI says
/// "unspecified" honestly instead of inventing a value.
abstract final class AdOptions {
  /// City ids in display order (major Egyptian cities/governorates).
  static const List<AdCity> cities = [
    AdCity('cairo', 'القاهرة', 'Cairo'),
    AdCity('giza', 'الجيزة', 'Giza'),
    AdCity('alexandria', 'الإسكندرية', 'Alexandria'),
    AdCity('mansoura', 'المنصورة', 'Mansoura'),
    AdCity('tanta', 'طنطا', 'Tanta'),
    AdCity('asyut', 'أسيوط', 'Asyut'),
    AdCity('zagazig', 'الزقازيق', 'Zagazig'),
    AdCity('ismailia', 'الإسماعيلية', 'Ismailia'),
    AdCity('port_said', 'بورسعيد', 'Port Said'),
    AdCity('suez', 'السويس', 'Suez'),
    AdCity('fayoum', 'الفيوم', 'Fayoum'),
    AdCity('beni_suef', 'بني سويف', 'Beni Suef'),
    AdCity('minya', 'المنيا', 'Minya'),
    AdCity('sohag', 'سوهاج', 'Sohag'),
    AdCity('qena', 'قنا', 'Qena'),
    AdCity('luxor', 'الأقصر', 'Luxor'),
    AdCity('aswan', 'أسوان', 'Aswan'),
    AdCity('damietta', 'دمياط', 'Damietta'),
    AdCity('kafr_el_sheikh', 'كفر الشيخ', 'Kafr El Sheikh'),
    AdCity('beheira_damanhour', 'البحيرة/دمنهور', 'Beheira/Damanhour'),
    AdCity('gharbia', 'الغربية', 'Gharbia'),
    AdCity('sharqia', 'الشرقية', 'Sharqia'),
    AdCity('qalyubia', 'القليوبية', 'Qalyubia'),
    AdCity('menoufia', 'المنوفية', 'Menoufia'),
    AdCity('red_sea', 'البحر الأحمر', 'Red Sea'),
    AdCity('south_sinai', 'جنوب سيناء', 'South Sinai'),
    AdCity('north_sinai', 'شمال سيناء', 'North Sinai'),
    AdCity('matrouh', 'مطروح', 'Matrouh'),
    AdCity('new_valley', 'الوادي الجديد', 'New Valley'),
    AdCity('other', 'أخرى', 'Other'),
  ];

  static bool isValidCityId(String? id) =>
      id != null && cities.any((city) => city.id == id);

  /// Localized city label, or '' for a legacy/unknown city id.
  static String cityLabel(String? id, String languageCode) {
    for (final city in cities) {
      if (city.id == id) {
        return languageCode == 'ar' ? city.nameAr : city.nameEn;
      }
    }
    return '';
  }

  /// Item condition ids in display order.
  static const List<String> conditions = [
    conditionNew,
    conditionUsedExcellent,
    conditionUsedGood,
    conditionUsedFair,
  ];
  static const String conditionNew = 'new';
  static const String conditionUsedExcellent = 'used_excellent';
  static const String conditionUsedGood = 'used_good';
  static const String conditionUsedFair = 'used_fair';

  static bool isValidCondition(String? value) =>
      value != null && conditions.contains(value);

  /// Cash-difference modes: a pure swap, or a swap where a cash
  /// difference on top is acceptable (amount optional/approximate).
  static const List<String> cashDifferenceModes = [cashPureSwap, cashAllowed];
  static const String cashPureSwap = 'pure_swap';
  static const String cashAllowed = 'cash_allowed';

  static bool isValidCashDifferenceMode(String? value) =>
      value != null && cashDifferenceModes.contains(value);

  /// Both coordinates present and inside the real ranges.
  static bool hasValidCoordinates(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) return false;
    return latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  /// Approximate straight-line distance in kilometres between two
  /// hand-entered coordinate pairs, or null when either side has no
  /// coordinates. The UI must never show a distance without both.
  static double? approximateDistanceKm(
    double? latitude1,
    double? longitude1,
    double? latitude2,
    double? longitude2,
  ) {
    if (!hasValidCoordinates(latitude1, longitude1) ||
        !hasValidCoordinates(latitude2, longitude2)) {
      return null;
    }
    const earthRadiusKm = 6371.0;
    double radians(double degrees) => degrees * math.pi / 180;
    final dLat = radians(latitude2! - latitude1!);
    final dLng = radians(longitude2! - longitude1!);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(radians(latitude1)) *
            math.cos(radians(latitude2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}

/// One selectable city/governorate with bilingual labels.
class AdCity {
  const AdCity(this.id, this.nameAr, this.nameEn);

  final String id;
  final String nameAr;
  final String nameEn;
}
