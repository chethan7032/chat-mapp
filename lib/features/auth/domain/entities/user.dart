class UserEntity {
  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
    this.activeStatus = false,
    this.darkMode = false,
    this.messengerColor,
  });

  final int id;
  final String name;
  final String email;
  final String? avatar;
  final bool activeStatus;
  final bool darkMode;
  final String? messengerColor;
}
