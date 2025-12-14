class Validators {
  // Empêcher l'instanciation
  Validators._();

  // Expressions régulières
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp _phoneRegex = RegExp(
    r'^(\+?33|0)[1-9](\d{2}){4}$',
  );

  static final RegExp _passwordUpperRegex = RegExp(r'[A-Z]');
  static final RegExp _passwordLowerRegex = RegExp(r'[a-z]');
  static final RegExp _passwordDigitRegex = RegExp(r'[0-9]');
  static final RegExp _passwordSpecialRegex = RegExp(r'[!@#$%^&*(),.?":{}|<>]');

  static final RegExp _urlRegex = RegExp(
    r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$',
  );

  // ========== Validations de base ==========

  /// Valide qu'un champ n'est pas vide
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null
          ? '$fieldName est requis'
          : 'Ce champ est requis';
    }
    return null;
  }

  /// Valide la longueur minimale
  static String? minLength(String? value, int min, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;

    if (value.length < min) {
      return fieldName != null
          ? '$fieldName doit contenir au moins $min caractères'
          : 'Doit contenir au moins $min caractères';
    }
    return null;
  }

  /// Valide la longueur maximale
  static String? maxLength(String? value, int max, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;

    if (value.length > max) {
      return fieldName != null
          ? '$fieldName ne peut pas dépasser $max caractères'
          : 'Ne peut pas dépasser $max caractères';
    }
    return null;
  }

  /// Valide une plage de longueur
  static String? lengthRange(String? value, int min, int max,
      {String? fieldName}) {
    if (value == null || value.isEmpty) return null;

    if (value.length < min || value.length > max) {
      return fieldName != null
          ? '$fieldName doit contenir entre $min et $max caractères'
          : 'Doit contenir entre $min et $max caractères';
    }
    return null;
  }

  // ========== Validation email ==========

  /// Valide le format d'un email
  static String? email(String? value) {
    if (value == null || value.isEmpty) return null;

    if (!_emailRegex.hasMatch(value)) {
      return 'Adresse email invalide';
    }
    return null;
  }

  /// Valide un email requis
  static String? requiredEmail(String? value) {
    final requiredError = required(value, fieldName: 'L\'email');
    if (requiredError != null) return requiredError;
    return email(value);
  }

  // ========== Validation téléphone ==========

  /// Valide un numéro de téléphone français
  static String? phone(String? value) {
    if (value == null || value.isEmpty) return null;

    // Nettoyer le numéro (enlever espaces, tirets, points)
    final cleanPhone = value.replaceAll(RegExp(r'[\s\-\.]'), '');

    if (!_phoneRegex.hasMatch(cleanPhone)) {
      return 'Numéro de téléphone invalide';
    }
    return null;
  }

  /// Valide un téléphone requis
  static String? requiredPhone(String? value) {
    final requiredError = required(value, fieldName: 'Le téléphone');
    if (requiredError != null) return requiredError;
    return phone(value);
  }

  // ========== Validation mot de passe ==========

  /// Valide un mot de passe avec critères de sécurité
  static String? password(
    String? value, {
    int minLength = 8,
    bool requireUppercase = true,
    bool requireLowercase = true,
    bool requireDigit = true,
    bool requireSpecialChar = true,
  }) {
    if (value == null || value.isEmpty) return null;

    if (value.length < minLength) {
      return 'Le mot de passe doit contenir au moins $minLength caractères';
    }

    if (requireUppercase && !_passwordUpperRegex.hasMatch(value)) {
      return 'Le mot de passe doit contenir au moins une majuscule';
    }

    if (requireLowercase && !_passwordLowerRegex.hasMatch(value)) {
      return 'Le mot de passe doit contenir au moins une minuscule';
    }

    if (requireDigit && !_passwordDigitRegex.hasMatch(value)) {
      return 'Le mot de passe doit contenir au moins un chiffre';
    }

    if (requireSpecialChar && !_passwordSpecialRegex.hasMatch(value)) {
      return 'Le mot de passe doit contenir au moins un caractère spécial';
    }

    return null;
  }

  /// Valide un mot de passe requis
  static String? requiredPassword(
    String? value, {
    int minLength = 8,
    bool requireUppercase = true,
    bool requireLowercase = true,
    bool requireDigit = true,
    bool requireSpecialChar = true,
  }) {
    final requiredError = required(value, fieldName: 'Le mot de passe');
    if (requiredError != null) return requiredError;

    return password(
      value,
      minLength: minLength,
      requireUppercase: requireUppercase,
      requireLowercase: requireLowercase,
      requireDigit: requireDigit,
      requireSpecialChar: requireSpecialChar,
    );
  }

  /// Valide que deux mots de passe correspondent
  static String? confirmPassword(String? value, String? originalPassword) {
    if (value == null || value.isEmpty) return null;

    if (value != originalPassword) {
      return 'Les mots de passe ne correspondent pas';
    }
    return null;
  }

  /// Valide la confirmation de mot de passe requise
  static String? requiredConfirmPassword(
      String? value, String? originalPassword) {
    final requiredError = required(value, fieldName: 'La confirmation');
    if (requiredError != null) return requiredError;
    return confirmPassword(value, originalPassword);
  }

  // ========== Validation numérique ==========

  /// Valide qu'une valeur est un nombre
  static String? numeric(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;

    if (double.tryParse(value) == null) {
      return fieldName != null
          ? '$fieldName doit être un nombre valide'
          : 'Doit être un nombre valide';
    }
    return null;
  }

  /// Valide qu'une valeur est un nombre entier
  static String? integer(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;

    if (int.tryParse(value) == null) {
      return fieldName != null
          ? '$fieldName doit être un nombre entier'
          : 'Doit être un nombre entier';
    }
    return null;
  }

  /// Valide qu'un nombre est positif
  static String? positiveNumber(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;

    final number = double.tryParse(value);
    if (number == null) {
      return 'Doit être un nombre valide';
    }

    if (number <= 0) {
      return fieldName != null
          ? '$fieldName doit être positif'
          : 'Doit être un nombre positif';
    }
    return null;
  }

  /// Valide qu'un nombre est dans une plage
  static String? numberRange(String? value, double min, double max,
      {String? fieldName}) {
    if (value == null || value.isEmpty) return null;

    final number = double.tryParse(value);
    if (number == null) {
      return 'Doit être un nombre valide';
    }

    if (number < min || number > max) {
      return fieldName != null
          ? '$fieldName doit être entre $min et $max'
          : 'Doit être entre $min et $max';
    }
    return null;
  }

  // ========== Validation montant ==========

  /// Valide un montant d'argent
  static String? amount(String? value, {bool allowZero = false}) {
    if (value == null || value.isEmpty) return null;

    // Remplacer virgule par point pour le parsing
    final cleanValue = value.replaceAll(',', '.');
    final amount = double.tryParse(cleanValue);

    if (amount == null) {
      return 'Montant invalide';
    }

    if (!allowZero && amount <= 0) {
      return 'Le montant doit être supérieur à 0';
    }

    if (amount < 0) {
      return 'Le montant ne peut pas être négatif';
    }

    return null;
  }

  /// Valide un montant requis
  static String? requiredAmount(String? value, {bool allowZero = false}) {
    final requiredError = required(value, fieldName: 'Le montant');
    if (requiredError != null) return requiredError;
    return amount(value, allowZero: allowZero);
  }

  // ========== Validation URL ==========

  /// Valide le format d'une URL
  static String? url(String? value) {
    if (value == null || value.isEmpty) return null;

    if (!_urlRegex.hasMatch(value)) {
      return 'URL invalide';
    }
    return null;
  }

  // ========== Validation nom/prénom ==========

  /// Valide un nom ou prénom
  static String? name(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;

    if (value.length < 2) {
      return fieldName != null
          ? '$fieldName doit contenir au moins 2 caractères'
          : 'Doit contenir au moins 2 caractères';
    }

    if (value.length > 50) {
      return fieldName != null
          ? '$fieldName ne peut pas dépasser 50 caractères'
          : 'Ne peut pas dépasser 50 caractères';
    }

    return null;
  }

  /// Valide un nom requis
  static String? requiredName(String? value, {String? fieldName}) {
    final requiredError = required(value, fieldName: fieldName ?? 'Le nom');
    if (requiredError != null) return requiredError;
    return name(value, fieldName: fieldName);
  }

  // ========== Validation date ==========

  /// Valide qu'une date est dans le futur
  static String? futureDate(DateTime? date, {String? fieldName}) {
    if (date == null) return null;

    if (date.isBefore(DateTime.now())) {
      return fieldName != null
          ? '$fieldName doit être dans le futur'
          : 'La date doit être dans le futur';
    }
    return null;
  }

  /// Valide qu'une date est dans le passé
  static String? pastDate(DateTime? date, {String? fieldName}) {
    if (date == null) return null;

    if (date.isAfter(DateTime.now())) {
      return fieldName != null
          ? '$fieldName doit être dans le passé'
          : 'La date doit être dans le passé';
    }
    return null;
  }

  /// Valide qu'une date est après une autre date
  static String? dateAfter(DateTime? date, DateTime? compareDate,
      {String? fieldName}) {
    if (date == null || compareDate == null) return null;

    if (date.isBefore(compareDate)) {
      return fieldName != null
          ? '$fieldName doit être après la date de référence'
          : 'La date doit être postérieure';
    }
    return null;
  }

  // ========== Composition de validateurs ==========

  /// Combine plusieurs validateurs
  static String? Function(String?) compose(
      List<String? Function(String?)> validators) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }

  // ========== Validateurs spécifiques à l'application ==========

  /// Valide un code de colocation (6 caractères alphanumériques)
  static String? colocCode(String? value) {
    if (value == null || value.isEmpty) return null;

    if (value.length != 6) {
      return 'Le code doit contenir 6 caractères';
    }

    if (!RegExp(r'^[A-Z0-9]{6}$').hasMatch(value.toUpperCase())) {
      return 'Code invalide (lettres et chiffres uniquement)';
    }

    return null;
  }

  /// Valide un code de colocation requis
  static String? requiredColocCode(String? value) {
    final requiredError = required(value, fieldName: 'Le code');
    if (requiredError != null) return requiredError;
    return colocCode(value);
  }

  /// Valide un nom de colocation
  static String? colocName(String? value) {
    return lengthRange(value, 3, 50, fieldName: 'Le nom de la colocation');
  }

  /// Valide un nom de colocation requis
  static String? requiredColocName(String? value) {
    final requiredError = required(value, fieldName: 'Le nom de la colocation');
    if (requiredError != null) return requiredError;
    return colocName(value);
  }
}
