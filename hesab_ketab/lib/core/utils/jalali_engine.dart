/// Pure Dart Jalali (Solar Hijri) Calendar Engine
/// Based on Roozbeh Pournader and Mohammad Toosi astronomical algorithm.
class JalaliDate implements Comparable<JalaliDate> {
  final int year;
  final int month;
  final int day;

  const JalaliDate(this.year, this.month, this.day);

  static const List<String> monthNames = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  static const List<String> weekDayNames = [
    'شنبه',
    'یکشنبه',
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
  ];

  static const List<String> weekDayShortNames = [
    'ش',
    'ی',
    'د',
    'س',
    'چ',
    'پ',
    'ج',
  ];

  String get monthName => monthNames[month - 1];

  /// Returns true if this Jalali year is a leap year (366 days)
  static bool isLeapYear(int jy) {
    const leapYears = [1, 5, 9, 13, 17, 22, 26, 30];
    return leapYears.contains(jy % 33);
  }

  bool get isLeap => isLeapYear(year);

  /// Returns days in a given Jalali month (1-12)
  static int daysInMonth(int jy, int jm) {
    if (jm <= 6) return 31;
    if (jm <= 11) return 30;
    return isLeapYear(jy) ? 30 : 29;
  }

  int get monthDays => daysInMonth(year, month);

  /// Convert Gregorian (Year, Month, Day) to Jalali
  static List<int> _gregorianToJalali(int gy, int gm, int gd) {
    final gDaysInMonth = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
    int gy2 = (gm > 2) ? (gy + 1) : gy;
    int gDayNo = 355666 +
        (365 * gy) +
        ((gy2 + 3) ~/ 4) -
        ((gy2 + 99) ~/ 100) +
        ((gy2 + 399) ~/ 400) +
        gd +
        gDaysInMonth[gm - 1];

    int jy = -1595 + (33 * (gDayNo ~/ 12053));
    gDayNo %= 12053;

    jy += 4 * (gDayNo ~/ 1461);
    gDayNo %= 1461;

    if (gDayNo > 365) {
      jy += ((gDayNo - 1) ~/ 365);
      gDayNo = (gDayNo - 1) % 365;
    }

    int jm;
    int jd;
    if (gDayNo < 186) {
      jm = 1 + (gDayNo ~/ 31);
      jd = 1 + (gDayNo % 31);
    } else {
      jm = 7 + ((gDayNo - 186) ~/ 30);
      jd = 1 + ((gDayNo - 186) % 30);
    }

    return [jy, jm, jd];
  }

  /// Convert Jalali to Gregorian
  static List<int> _jalaliToGregorian(int jy, int jm, int jd) {
    int jyBase = jy + 1595;
    int jDayNo = -355668 +
        (365 * jyBase) +
        ((jyBase ~/ 33) * 8) +
        (((jyBase % 33) + 3) ~/ 4) +
        jd +
        ((jm < 7) ? ((jm - 1) * 31) : (((jm - 7) * 30) + 186));

    int gy = 400 * (jDayNo ~/ 146097);
    jDayNo %= 146097;

    if (jDayNo > 36524) {
      gy += 100 * (--jDayNo ~/ 36524);
      jDayNo %= 36524;
      if (jDayNo >= 365) jDayNo++;
    }

    gy += 4 * (jDayNo ~/ 1461);
    jDayNo %= 1461;

    if (jDayNo > 365) {
      gy += ((jDayNo - 1) ~/ 365);
      jDayNo = (jDayNo - 1) % 365;
    }

    int gd = jDayNo + 1;
    final salA = [
      0,
      31,
      ((gy % 4 == 0 && gy % 100 != 0) || (gy % 400 == 0)) ? 29 : 28,
      31,
      30,
      31,
      30,
      31,
      31,
      30,
      31,
      30,
      31
    ];
    int gm = 0;
    while (gm < 13 && gd > salA[gm]) {
      gd -= salA[gm];
      gm++;
    }

    return [gy, gm, gd];
  }

  /// Create Jalali from Gregorian DateTime
  factory JalaliDate.fromDateTime(DateTime dt) {
    final res = _gregorianToJalali(dt.year, dt.month, dt.day);
    return JalaliDate(res[0], res[1], res[2]);
  }

  /// Convert to Gregorian DateTime
  DateTime toDateTime() {
    final res = _jalaliToGregorian(year, month, day);
    return DateTime(res[0], res[1], res[2]);
  }

  /// Current Jalali date
  factory JalaliDate.now() {
    return JalaliDate.fromDateTime(DateTime.now());
  }

  /// Day of week: 0 = Shanbeh, 1 = Yekshanbeh, ..., 6 = Jomeh
  int get weekDay {
    DateTime dt = toDateTime();
    switch (dt.weekday) {
      case DateTime.saturday:
        return 0;
      case DateTime.sunday:
        return 1;
      case DateTime.monday:
        return 2;
      case DateTime.tuesday:
        return 3;
      case DateTime.wednesday:
        return 4;
      case DateTime.thursday:
        return 5;
      case DateTime.friday:
        return 6;
      default:
        return 0;
    }
  }

  String get weekDayName => weekDayNames[weekDay];
  String get weekDayShortName => weekDayShortNames[weekDay];

  /// Format as YYYY/MM/DD
  String formatShort() {
    String m = month.toString().padLeft(2, '0');
    String d = day.toString().padLeft(2, '0');
    return '$year/$m/$d';
  }

  /// Format as "۱۵ اردیبهشت ۱۴۰۳"
  String formatFull() {
    return '$day $monthName $year';
  }

  /// Copy with changes
  JalaliDate copyWith({int? year, int? month, int? day}) {
    return JalaliDate(
      year ?? this.year,
      month ?? this.month,
      day ?? this.day,
    );
  }

  /// Add days
  JalaliDate addDays(int days) {
    DateTime dt = toDateTime().add(Duration(days: days));
    return JalaliDate.fromDateTime(dt);
  }

  /// Add months
  JalaliDate addMonths(int months) {
    int totalMonths = (year * 12) + (month - 1) + months;
    int newYear = totalMonths ~/ 12;
    int newMonth = (totalMonths % 12) + 1;
    int maxDay = daysInMonth(newYear, newMonth);
    int newDay = day > maxDay ? maxDay : day;
    return JalaliDate(newYear, newMonth, newDay);
  }

  @override
  int compareTo(JalaliDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JalaliDate &&
          runtimeType == other.runtimeType &&
          year == other.year &&
          month == other.month &&
          day == other.day;

  @override
  int get hashCode => year.hashCode ^ month.hashCode ^ day.hashCode;

  @override
  String toString() => formatShort();
}
