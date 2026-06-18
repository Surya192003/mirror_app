class GroundingAnchor {
  final String id;
  final String pet;
  final String lovedOneName;
  final String lovedOnePhone;
  final String comfortFood;

  GroundingAnchor({
    required this.id,
    required this.pet,
    required this.lovedOneName,
    required this.lovedOnePhone,
    required this.comfortFood,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'pet': pet,
        'lovedOneName': lovedOneName,
        'lovedOnePhone': lovedOnePhone,
        'comfortFood': comfortFood,
      };

  factory GroundingAnchor.fromJson(Map<String, dynamic> json) => GroundingAnchor(
        id: json['id'],
        pet: json['pet'] ?? 'Cat',
        lovedOneName: json['lovedOneName'] ?? 'Mom',
        lovedOnePhone: json['lovedOnePhone'] ?? '',
        comfortFood: json['comfortFood'] ?? 'Chai',
      );
}