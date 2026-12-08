/// Static board data: the deeds printed on the physical board.
///
/// Boards are loaded from `assets/boards/*.json`, so a regional board
/// (or a Romanian street-name edition) is just another asset.
library;

enum PropertyKind { street, railroad, utility }

/// Colour groups of the classic board, plus the two non-street groups.
enum ColorGroup {
  brown,
  lightBlue,
  pink,
  orange,
  red,
  yellow,
  green,
  darkBlue,
  railroad,
  utility;

  static ColorGroup parse(String raw) =>
      ColorGroup.values.firstWhere((g) => g.name == raw);
}

class PropertyDef {
  const PropertyDef({
    required this.id,
    required this.name,
    required this.position,
    required this.group,
    required this.kind,
    required this.price,
    required this.mortgageValue,
    this.rentTable = const [],
    this.houseCost = 0,
  });

  final String id;
  final String name;
  final int position;
  final ColorGroup group;
  final PropertyKind kind;
  final int price;
  final int mortgageValue;

  /// Streets only: `[base, 1 house, 2, 3, 4, hotel]`.
  final List<int> rentTable;
  final int houseCost;

  bool get isStreet => kind == PropertyKind.street;

  factory PropertyDef.fromJson(Map<String, dynamic> json) => PropertyDef(
        id: json['id'] as String,
        name: json['name'] as String,
        position: json['position'] as int,
        group: ColorGroup.parse(json['group'] as String),
        kind: PropertyKind.values.byName(json['kind'] as String),
        price: json['price'] as int,
        mortgageValue: json['mortgage'] as int,
        rentTable: (json['rent'] as List?)?.cast<int>() ?? const [],
        houseCost: json['houseCost'] as int? ?? 0,
      );
}

class Board {
  Board({
    required this.id,
    required this.name,
    required this.goSalary,
    required this.startingCash,
    required List<PropertyDef> properties,
  })  : properties = List.unmodifiable(properties),
        _byId = {for (final p in properties) p.id: p};

  final String id;
  final String name;
  final int goSalary;
  final int startingCash;
  final List<PropertyDef> properties;
  final Map<String, PropertyDef> _byId;

  PropertyDef operator [](String id) => _byId[id]!;
  PropertyDef? tryGet(String id) => _byId[id];

  /// The same board with different street names. Ids, prices and rents are
  /// unchanged, so games and LAN peers stay compatible across name sets.
  Board renamed(Map<String, String> names) => Board(
        id: id,
        name: name,
        goSalary: goSalary,
        startingCash: startingCash,
        properties: [
          for (final p in properties)
            PropertyDef(
              id: p.id,
              name: names[p.id] ?? p.name,
              position: p.position,
              group: p.group,
              kind: p.kind,
              price: p.price,
              mortgageValue: p.mortgageValue,
              rentTable: p.rentTable,
              houseCost: p.houseCost,
            ),
        ],
      );

  List<PropertyDef> inGroup(ColorGroup group) =>
      properties.where((p) => p.group == group).toList();

  factory Board.fromJson(Map<String, dynamic> json) => Board(
        id: json['id'] as String,
        name: json['name'] as String,
        goSalary: json['goSalary'] as int,
        startingCash: json['startingCash'] as int,
        properties: (json['properties'] as List)
            .map((e) => PropertyDef.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
