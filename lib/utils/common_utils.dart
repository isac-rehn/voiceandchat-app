String convertTime(String second) {
  try {
    DateTime date = DateTime.fromMillisecondsSinceEpoch(int.parse(second));
    var hour = date.hour < 9 ? "0${date.hour}" : date.hour;
    var min = date.minute < 9 ? "0${date.minute}" : date.minute;
    return "$hour : $min";
  } catch (e) {
    return "00:00";
  }
}

String getMonthName(String dateStr) {
  try {
    DateTime date = DateTime.parse(dateStr);
    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return monthNames[date.month - 1];
  } catch (e) {
    print(e);
  }

  return "";
}

String getDay(String dateStr) {
  try {
    DateTime date = DateTime.parse(dateStr);
    return date.day.toString(); // returns '21' for "2025-04-21"
  } catch (e) {
    print(e);
  }

  return "";
}
