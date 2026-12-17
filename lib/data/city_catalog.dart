
class City {
  const City({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.sourceUrl,
  });

  final String name;
  final double latitude;
  final double longitude;
  final String sourceUrl;
}

const cities = <City>[
  City(
    name: 'นครราชสีมา',
    latitude: 15.0000,
    longitude: 102.1000,
    sourceUrl:
        'https://www.getty.edu/vow/TGNFullDisplay?english=Y&find&nation&place&subjectid=7000979',
  ),
  City(
    name: 'กรุงเทพมหานคร',
    latitude: 13.7530,
    longitude: 100.5010,
    sourceUrl:
        'https://www.getty.edu/vow/TGNFullDisplay?english=Y&find=1109172&nation&place&subjectid=7000983',
  ),
  City(
    name: 'เชียงใหม่',
    latitude: 18.8000,
    longitude: 98.9833,
    sourceUrl:
        'https://www.getty.edu/vow/TGNFullDisplay?english=Y&find&nation&place&subjectid=7005219',
  ),
];
