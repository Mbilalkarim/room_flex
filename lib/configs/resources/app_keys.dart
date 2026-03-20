class TextKeys {
  static AuthKeys authViewKeys = AuthKeys();
  static UpdateProfileKeys updateProfileKeys = UpdateProfileKeys();
}

class AuthKeys {
  String email = "AuthKeys/email";
  String password = "AuthKeys/password";
}

class UpdateProfileKeys {
  String name = "UpdateProfile/name";
  String email = "UpdateProfile/email";
  String phone = "UpdateProfile/phone";
  String address = "UpdateProfile/address";
  String country = "UpdateProfile/country";
  String city = "UpdateProfile/city";
  String zipcode = "UpdateProfile/zipcode";
}
