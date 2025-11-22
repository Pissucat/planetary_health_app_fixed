class Prescription {
  final String name;
  final String description; // e.g. "small purple pill"
  final String time; // e.g. "10:00 AM"
  final String frequency; // e.g. "Daily"

  Prescription({
    required this.name,
    required this.description,
    required this.time,
    required this.frequency,
  });

  Map<String, dynamic> toJson() => {
    "name": name,
    "description": description,
    "time": time,
    "frequency": frequency,
  };

  factory Prescription.fromJson(Map<String, dynamic> json) => Prescription(
    name: json["name"],
    description: json["description"],
    time: json["time"],
    frequency: json["frequency"],
  );
}
