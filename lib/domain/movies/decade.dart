/// Ten calendar years from [firstYear], such as 2010 to 2019.
final class Decade {
  const Decade.ofYear(int year) : firstYear = year - year % 10;

  final int firstYear;

  @override
  bool operator ==(Object other) =>
      other is Decade && other.firstYear == firstYear;

  @override
  int get hashCode => firstYear.hashCode;
}
