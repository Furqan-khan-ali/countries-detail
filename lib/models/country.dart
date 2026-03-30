class Country {
  final String? commonName;
  final String? officialName;
  final String? cioc;
  final String? currencySymbol;
  final String? currencyName;
  final String? capital;
  final List<String> languages;
  final List<String> borders;
  final String? flagPng;
  final String? region;
  final int? population;

  Country({
    required this.commonName,
    required this.officialName,
    required this.cioc,
    required this.currencySymbol,
    required this.currencyName,
    required this.capital,
    required this.languages,
    required this.borders,
    required this.flagPng,
    required this.region,
    required this.population,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as Map<String, dynamic>?;
    final currencies = json['currencies'] as Map<String, dynamic>?;
    final flags = json['flags'] as Map<String, dynamic>?;

    String? currencySymbol;
    String? currencyName;
    if (currencies != null && currencies.isNotEmpty) {
      final first = currencies.entries.first.value as Map<String, dynamic>;
      currencySymbol = first['symbol']?.toString();
      currencyName = first['name']?.toString();
    }

    final List<String> capitalList =
        (json['capital'] as List?)?.map((e) => e.toString()).toList() ??
            <String>[];
    final Map<String, dynamic>? langsMapRaw =
        json['languages'] as Map<String, dynamic>?;
    final List<String> langsList =
        langsMapRaw?.values.map((v) => v.toString()).toList() ?? <String>[];
    final List<String> bordersList =
        (json['borders'] as List?)?.map((e) => e.toString()).toList() ??
            <String>[];

    return Country(
      commonName: name != null ? name['common']?.toString() : null,
      officialName: name != null ? name['official']?.toString() : null,
      cioc: json['cioc']?.toString(),
      currencySymbol: currencySymbol,
      currencyName: currencyName,
      capital: capitalList.isNotEmpty ? capitalList.first : null,
      languages: langsList,
      borders: bordersList,
      flagPng: flags != null ? flags['png']?.toString() : null,
      region: json['region']?.toString(),
      population: (json['population'] as num?)?.toInt(),
    );
  }
}
