/// Impact factors are supplied by a deployment after documenting the source,
/// geography, pathway and date. No generic CO2 factor is assumed by default.
class ImpactService {
  final Map<String, double> kgCo2eAvoidedPerKgByMaterial;
  final Map<String, double> virginDisplacementFractionByMaterial;
  const ImpactService({
    this.kgCo2eAvoidedPerKgByMaterial = const {},
    this.virginDisplacementFractionByMaterial = const {},
  });

  double? estimatedCo2eKg(String material, double recoveredKg) {
    final factor = kgCo2eAvoidedPerKgByMaterial[material.toLowerCase()];
    return factor == null ? null : recoveredKg * factor;
  }

  double? estimatedVirginDisplacementKg(String material, double recoveredKg) {
    final fraction =
        virginDisplacementFractionByMaterial[material.toLowerCase()];
    return fraction == null ? null : recoveredKg * fraction.clamp(0, 1);
  }
}
