class FieldValidators {
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName est requis.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Un e-mail est requis.';
    }
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Adresse e-mail invalide.';
    }
    return null;
  }

  static String? validateEmailWithoutEmpty(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Empty or space-only input is valid
    }
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Adresse e-mail invalide.';
    }
    return null;
  }

  static String? validateURL(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Un lien est requis.';
    }

    final urlRegex = RegExp(r'^(https?:\/\/)?'
        r'(([a-zA-Z0-9-]+\.)+[a-zA-Z]{2,})'
        r'(\/[^\s]*)?$');

    if (!urlRegex.hasMatch(value)) {
      return 'Lien invalide.';
    }

    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le numéro de téléphone est requis.';
    }
    final phoneRegex = RegExp(r'^\+?[0-9]{10,15}$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Numéro de téléphone invalide.';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.trim().isEmpty) {
      return 'Confirmer que le mot de passe est requis.';
    }
    if (value != password) {
      return 'Les mots de passe ne correspondent pas.';
    }
    return null;
  }

  // Validate Name
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return "Le nom ne peut pas être vide";
    }
    final RegExp nameRegex = RegExp(r"^[a-zA-Z\s.'-]{2,50}$");
    if (!nameRegex.hasMatch(value)) {
      return "Entrez un nom valide (2 à 50 caractères)";
    }
    return null;
  }

  // Validate Name
  static String? validateNameWithoutEmpty(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Empty or space-only input is valid
    }
    final RegExp nameRegex = RegExp(r"^[a-zA-Z\s.'-]{2,50}$");
    if (!nameRegex.hasMatch(value)) {
      return "Entrez un nom valide (2 à 50 caractères)";
    }
    return null;
  }

  static String? validateAffiliateCode(String? value) {
    if (value == null || value.isEmpty) {
      return "Le code d’affiliation ne peut pas être vide";
    }
    return null;
  }

  // Validate Number (General)
  static String? validateNumber(String? value) {
    if (value == null || value.isEmpty) {
      return "Le numéro ne peut pas être vide";
    }
    final RegExp numberRegex = RegExp(r'^\d+$');
    if (!numberRegex.hasMatch(value)) {
      return "Entrez un numéro valide";
    }
    return null;
  }

  static String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Le prix ne peut pas être vide";
    }

    // ✅ Updated regex: no leading zero allowed
    // First group must start with 1–9, followed by up to 2 digits
    // Then optional groups of 3 digits separated by spaces
    final RegExp priceRegex = RegExp(r'^[1-9]\d{0,2}(?: \d{3})*$');

    if (!priceRegex.hasMatch(value)) {
      return "Entrez un prix valide";
    }

    // Remove spaces and parse to int to ensure value > 0
    final int numericValue = int.tryParse(value.replaceAll(' ', '')) ?? 0;
    if (numericValue == 0) {
      return "Le prix ne peut pas être zéro";
    }

    return null; // ✅ valid
  }


  static String? validateOnlyDigitsWithDecimal(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Le champ ne peut pas être vide";
    }

    // Regex that allows numbers with at least one digit after the decimal point
    final RegExp decimalRegex = RegExp(r'^\d+(\.\d+)?$');

    if (!decimalRegex.hasMatch(value) || value.endsWith('.')) {
      return "Seuls les chiffres et les décimales valides sont autorisés";
    }

    return null;
  }

  // Validate Empty Field
  static String? validateEmpty(String? value) {
    if (value == null || value.isEmpty) {
      return "Le champ ne peut pas être vide";
    }
    return null;
  }

  // Validate Only Digits
  static String? validateOnlyDigits(String? value) {
    if (value == null || value.isEmpty) {
      return "Le champ ne peut pas être vide";
    }
    final RegExp digitsRegex = RegExp(r'^\d+$');
    if (!digitsRegex.hasMatch(value)) {
      return "Seuls les chiffres sont autorisés";
    }
    return null;
  }

  // Validate Phone Number
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return "Le numéro de téléphone ne peut pas être vide";
    }
    final RegExp phoneRegex = RegExp(r'^\+?[1-9]\d{1,14}$');
    if (!phoneRegex.hasMatch(value)) {
      return "Entrez un numéro de téléphone valide";
    }
    return null;
  }

  static String? validateFrenchPhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return "Le numéro de téléphone ne peut pas être vide";
    }

    // Remove all spaces for validation
    String cleanedValue = value.replaceAll(' ', '');

    // Check if it starts with +33
    if (!cleanedValue.startsWith('+33')) {
      return "Le numéro doit commencer par +33";
    }

    // Remove +33 prefix to check the remaining digits
    String phoneDigits = cleanedValue.substring(3);

    // French phone numbers should have exactly 9 digits after +33
    // Format: +33 1 09 75 83 51
    if (phoneDigits.length != 9) {
      return "Le numéro doit contenir 9 chiffres";
    }

    // Check if all remaining characters are digits
    final RegExp digitsOnly = RegExp(r'^\d+$');
    if (!digitsOnly.hasMatch(phoneDigits)) {
      return "Le numéro ne doit contenir que des chiffres";
    }

    // French phone numbers start with 1-9 (not 0)
    if (!RegExp(r'^[1-9]').hasMatch(phoneDigits)) {
      return "Numéro de téléphone invalide";
    }

    return null; // Valid
  }

  static String? validatePhoneNumberWithoutEmpty(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Empty or space-only input is valid
    }
    final RegExp phoneRegex = RegExp(r'^\+?[1-9]\d{1,14}$');
    if (!phoneRegex.hasMatch(value.trim())) {
      return "Entrez un numéro de téléphone valide";
    }
    return null;
  }

  // Validate Alphanumeric
  static String? validateAlphanumeric(String? value) {
    if (value == null || value.isEmpty) {
      return "Le champ ne peut pas être vide";
    }
    final RegExp alphanumericRegex = RegExp(r'^[a-zA-Z0-9]+$');
    if (!alphanumericRegex.hasMatch(value)) {
      return "Seuls les caractères alphanumériques sont autorisés";
    }
    return null;
  }

  static String? validateMaxPriceField(String? value, String? minPriceVal) {
    // Parse values
    final minPrice = int.tryParse(
      minPriceVal?.replaceAll(RegExp(r'[^\d]'), '') ?? '',
    );
    final maxPrice = int.tryParse(
      value?.replaceAll(RegExp(r'[^\d]'), '') ?? '',
    );

    // if (maxPrice == null) {
    //   return 'Prix maximum invalide';
    // }

    if (maxPrice != null && minPrice != null && maxPrice <= minPrice) {
      return 'le prix maximum doit être supérieur au prix minimum';
    }

    return null;
  }

  static String? validateMaxPlotField(String? value, String? minPlotVal) {
    // Parse values
    final minPlot = int.tryParse(
      minPlotVal?.replaceAll(RegExp(r'[^\d]'), '') ?? '',
    );
    final maxPlot = int.tryParse(
      value?.replaceAll(RegExp(r'[^\d]'), '') ?? '',
    );

    // if (maxPrice == null) {
    //   return 'Prix maximum invalide';
    // }

    if (maxPlot != null && minPlot != null && maxPlot <= minPlot) {
      return 'la superficie maximale du terrain doit être supérieure à la superficie minimale du terrain';
    }

    return null;
  }
}
