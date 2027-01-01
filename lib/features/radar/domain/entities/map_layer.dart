/// What the weather map shows on top of the base map.
enum MapLayer {
  precipitation('Rain'),
  temperature('Temperature'),
  cloudCover('Clouds');

  const MapLayer(this.label);

  final String label;
}
