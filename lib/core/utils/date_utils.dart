import 'package:intl/intl.dart';

class AppDateUtils {
  // Empêcher l'instanciation
  AppDateUtils._();

  // Formats de date courants
  static const String formatDateShort = 'dd/MM/yyyy'; // 25/11/2024
  static const String formatDateMedium = 'dd MMM yyyy'; // 25 nov 2024
  static const String formatDateLong = 'dd MMMM yyyy'; // 25 novembre 2024
  static const String formatDateFull =
      'EEEE dd MMMM yyyy'; // lundi 25 novembre 2024
  static const String formatTime = 'HH:mm'; // 14:30
  static const String formatTimeWithSeconds = 'HH:mm:ss'; // 14:30:45
  static const String formatDateTime = 'dd/MM/yyyy HH:mm'; // 25/11/2024 14:30
  static const String formatDateTimeFull =
      'dd/MM/yyyy à HH:mm'; // 25/11/2024 à 14:30
  static const String formatISO =
      "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"; // 2024-11-25T14:30:00.000Z

  /// Formate une date selon le format spécifié
  static String formatDate(DateTime date, {String format = formatDateShort}) {
    try {
      return DateFormat(format, 'fr_FR').format(date);
    } catch (e) {
      return date.toString();
    }
  }

  /// Formate une date en format court (dd/MM/yyyy)
  static String toShortDate(DateTime date) {
    return formatDate(date, format: formatDateShort);
  }

  /// Formate une date en format moyen (dd MMM yyyy)
  static String toMediumDate(DateTime date) {
    return formatDate(date, format: formatDateMedium);
  }

  /// Formate une date en format long (dd MMMM yyyy)
  static String toLongDate(DateTime date) {
    return formatDate(date, format: formatDateLong);
  }

  /// Formate l'heure (HH:mm)
  static String toTime(DateTime date) {
    return formatDate(date, format: formatTime);
  }

  /// Formate date et heure (dd/MM/yyyy à HH:mm)
  static String toDateTime(DateTime date) {
    return formatDate(date, format: formatDateTimeFull);
  }

  /// Convertit une date en format ISO 8601
  static String toISO(DateTime date) {
    return date.toUtc().toIso8601String();
  }

  /// Parse une date depuis un format ISO 8601
  static DateTime? fromISO(String dateString) {
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  /// Retourne une date relative (ex: "Aujourd'hui", "Hier", "Il y a 3 jours")
  static String getRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);
    final difference = today.difference(dateOnly).inDays;

    if (dateOnly == today) {
      return 'Aujourd\'hui';
    } else if (dateOnly == yesterday) {
      return 'Hier';
    } else if (difference > 0 && difference < 7) {
      return 'Il y a $difference jour${difference > 1 ? 's' : ''}';
    } else if (difference >= 7 && difference < 30) {
      final weeks = (difference / 7).floor();
      return 'Il y a $weeks semaine${weeks > 1 ? 's' : ''}';
    } else if (difference >= 30 && difference < 365) {
      final months = (difference / 30).floor();
      return 'Il y a $months mois';
    } else if (difference >= 365) {
      final years = (difference / 365).floor();
      return 'Il y a $years an${years > 1 ? 's' : ''}';
    } else {
      return toShortDate(date);
    }
  }

  /// Retourne un temps relatif (ex: "À l'instant", "Il y a 5 minutes")
  static String getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'À l\'instant';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return 'Il y a $minutes minute${minutes > 1 ? 's' : ''}';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return 'Il y a $hours heure${hours > 1 ? 's' : ''}';
    } else {
      return getRelativeDate(dateTime);
    }
  }

  /// Vérifie si une date est aujourd'hui
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Vérifie si une date est hier
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }

  /// Vérifie si une date est dans le futur
  static bool isFuture(DateTime date) {
    return date.isAfter(DateTime.now());
  }

  /// Vérifie si une date est dans le passé
  static bool isPast(DateTime date) {
    return date.isBefore(DateTime.now());
  }

  /// Retourne le début du jour (00:00:00)
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Retourne la fin du jour (23:59:59)
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  /// Retourne le début du mois
  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  /// Retourne la fin du mois
  static DateTime endOfMonth(DateTime date) {
    final nextMonth = date.month == 12
        ? DateTime(date.year + 1, 1, 1)
        : DateTime(date.year, date.month + 1, 1);
    return nextMonth.subtract(const Duration(microseconds: 1));
  }

  /// Retourne le nombre de jours entre deux dates
  static int daysBetween(DateTime from, DateTime to) {
    final fromDate = DateTime(from.year, from.month, from.day);
    final toDate = DateTime(to.year, to.month, to.day);
    return toDate.difference(fromDate).inDays;
  }

  /// Ajoute des jours à une date
  static DateTime addDays(DateTime date, int days) {
    return date.add(Duration(days: days));
  }

  /// Ajoute des mois à une date
  static DateTime addMonths(DateTime date, int months) {
    final newMonth = date.month + months;
    final yearOffset = (newMonth - 1) ~/ 12;
    final month = ((newMonth - 1) % 12) + 1;

    return DateTime(
      date.year + yearOffset,
      month,
      date.day,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
      date.microsecond,
    );
  }

  /// Retourne le nom du jour de la semaine
  static String getDayName(DateTime date) {
    return DateFormat('EEEE', 'fr_FR').format(date);
  }

  /// Retourne le nom du mois
  static String getMonthName(DateTime date) {
    return DateFormat('MMMM', 'fr_FR').format(date);
  }

  /// Vérifie si deux dates sont le même jour
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// Retourne l'âge à partir d'une date de naissance
  static int getAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;

    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }

    return age;
  }

  /// Formate une durée en texte lisible
  static String formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays} jour${duration.inDays > 1 ? 's' : ''}';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} heure${duration.inHours > 1 ? 's' : ''}';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} minute${duration.inMinutes > 1 ? 's' : ''}';
    } else {
      return '${duration.inSeconds} seconde${duration.inSeconds > 1 ? 's' : ''}';
    }
  }

  /// Parse une date depuis une chaîne avec un format spécifique
  static DateTime? parseDate(String dateString,
      {String format = formatDateShort}) {
    try {
      return DateFormat(format, 'fr_FR').parse(dateString);
    } catch (e) {
      return null;
    }
  }

  /// Retourne une liste de dates entre deux dates
  static List<DateTime> getDateRange(DateTime start, DateTime end) {
    final dates = <DateTime>[];
    var current = startOfDay(start);
    final endDate = startOfDay(end);

    while (!current.isAfter(endDate)) {
      dates.add(current);
      current = addDays(current, 1);
    }

    return dates;
  }
}
