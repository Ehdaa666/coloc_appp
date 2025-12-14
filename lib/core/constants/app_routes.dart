class AppRoutes {
  // Empêcher l'instanciation de cette classe
  AppRoutes._();

  // Routes d'authentification
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String verifyEmail = '/verify-email';

  // Routes principales
  static const String home = '/home';
  static const String dashboard = '/dashboard';

  // Routes de colocation
  static const String colocList = '/coloc/list';
  static const String colocDetails = '/coloc/details';
  static const String colocCreate = '/coloc/create';
  static const String colocEdit = '/coloc/edit';
  static const String colocJoin = '/coloc/join';

  // Routes de profil
  static const String profile = '/profile';
  static const String profileEdit = '/profile/edit';
  static const String profileSettings = '/profile/settings';

  // Routes de dépenses
  static const String expenses = '/expenses';
  static const String expenseDetails = '/expense/details';
  static const String expenseCreate = '/expense/create';
  static const String expenseEdit = '/expense/edit';

  // Routes de tâches
  static const String tasks = '/tasks';
  static const String taskDetails = '/task/details';
  static const String taskCreate = '/task/create';
  static const String taskEdit = '/task/edit';

  // Routes de courses
  static const String shopping = '/shopping';
  static const String shoppingList = '/shopping/list';
  static const String shoppingListDetails = '/shopping/list/details';
  static const String shoppingListCreate = '/shopping/list/create';

  // Routes de discussions
  static const String chat = '/chat';
  static const String chatRoom = '/chat/room';
  static const String chatRoomDetails = '/chat/room/details';

  // Routes de notifications
  static const String notifications = '/notifications';
  static const String notificationSettings = '/notification/settings';

  // Routes de règles et accords
  static const String rules = '/rules';
  static const String ruleDetails = '/rule/details';
  static const String ruleCreate = '/rule/create';

  // Routes d'événements
  static const String events = '/events';
  static const String eventDetails = '/event/details';
  static const String eventCreate = '/event/create';

  // Routes de paramètres
  static const String settings = '/settings';
  static const String settingsAccount = '/settings/account';
  static const String settingsPrivacy = '/settings/privacy';
  static const String settingsNotifications = '/settings/notifications';
  static const String settingsLanguage = '/settings/language';
  static const String settingsTheme = '/settings/theme';
  static const String settingsAbout = '/settings/about';
  static const String settingsHelp = '/settings/help';

  // Routes d'aide et support
  static const String help = '/help';
  static const String faq = '/faq';
  static const String contact = '/contact';
  static const String termsOfService = '/terms-of-service';
  static const String privacyPolicy = '/privacy-policy';

  // Méthodes utilitaires pour la navigation avec paramètres
  static String colocDetailsWithId(String id) => '$colocDetails?id=$id';
  static String expenseDetailsWithId(String id) => '$expenseDetails?id=$id';
  static String taskDetailsWithId(String id) => '$taskDetails?id=$id';
  static String chatRoomWithId(String id) => '$chatRoom?id=$id';
  static String eventDetailsWithId(String id) => '$eventDetails?id=$id';
}
