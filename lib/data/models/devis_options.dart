class DevisOptions {
  final List<String> typesBois;
  final List<String> dimensions;
  final List<String> epaisseurs;
  final List<String> finitions;

  DevisOptions({
    required this.typesBois,
    required this.dimensions,
    required this.epaisseurs,
    required this.finitions,
  });

  factory DevisOptions.fromJson(Map<String, dynamic> json) => DevisOptions(
        typesBois: List<String>.from((json['types_bois'] as List?)?.map((e) => e.toString()) ?? []),
        dimensions: List<String>.from((json['dimensions'] as List?)?.map((e) => e.toString()) ?? []),
        epaisseurs: List<String>.from((json['epaisseurs'] as List?)?.map((e) => e.toString()) ?? []),
        finitions: List<String>.from((json['finitions'] as List?)?.map((e) => e.toString()) ?? []),
      );
}
