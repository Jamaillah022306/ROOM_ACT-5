class DemoAuth {
  static String? registeredUsername;
  static String? registeredPassword;
  static String? currentUsername;

  // Name nga ipakita sa app (dili ang login username)
  static const String adminDisplayName = 'Jamaillah';

  static String displayNameFor(String username) {
    if (username == 'admin') return adminDisplayName;
    return username;
  }

  static bool login(String username, String password) {
    final isAdmin =
        username == 'admin' && password == 'admin123';

    final isRegisteredUser =
        registeredUsername != null &&
        username == registeredUsername &&
        password == registeredPassword;

    if (isAdmin || isRegisteredUser) {
      currentUsername = username;
      return true;
    }
    return false;
  }

  static void register(String username, String password) {
    registeredUsername = username;
    registeredPassword = password;
  }

  static void logout() {
    currentUsername = null;
  }
}