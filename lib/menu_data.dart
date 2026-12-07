// Menú ORIGINAL de Master Taco (el que trae la app al instalarla).
// Para cambiar precios o productos usa la app: Configuración > Editar menú.
// Los cambios se guardan en cada celular.
//
// MenuItem(nombre, precio, desc: 'texto opcional', choices: [opciones])
// Si un producto tiene "choices", al tocarlo la app pregunta cuál elegir
// (por ejemplo el tipo de carne).

class MenuItem {
  final String name;
  final int price;
  final String? desc;
  final List<String> choices;

  const MenuItem(this.name, this.price, {this.desc, this.choices = const []});

  Map<String, dynamic> toJson() => {
        'name': name,
        'price': price,
        if (desc != null && desc!.isNotEmpty) 'desc': desc,
        if (choices.isNotEmpty) 'choices': choices,
      };

  factory MenuItem.fromJson(Map<String, dynamic> j) => MenuItem(
        j['name'] as String,
        (j['price'] as num).toInt(),
        desc: j['desc'] as String?,
        choices: [
          for (final c in (j['choices'] as List? ?? const [])) c as String,
        ],
      );
}

class MenuCategory {
  final String name;
  final List<MenuItem> items;

  const MenuCategory(this.name, this.items);
}

const List<String> _puerco = ['Pastor', 'Asada', 'Alambre', 'Master'];
const List<String> _res = ['Asada', 'Alambre', 'Norteño', 'Texano', 'Master'];

const List<MenuCategory> defaultMenu = [
  MenuCategory('Tacos', [
    MenuItem('Tacos de pastor', 70,
        desc: 'Cebolla, cilantro y piña. Orden con 5 tacos'),
    MenuItem('Alambre de pastor', 110,
        desc: 'Pastor con cebolla, chile chilaca y tomate, en platillo'),
    MenuItem('Alambre de puerco', 115,
        desc: 'Puerco con cebolla, chile chilaca y tomate, en platillo'),
    MenuItem('Master especial de puerco', 120,
        desc: 'Pastor y puerco con cebolla, chilaca, tomate y queso fundido'),
    MenuItem('Asada de res', 145, desc: 'Carne con cebolla, en platillo'),
    MenuItem('Asada de puerco', 110, desc: 'Puerco con cebolla, en platillo'),
    MenuItem('Arrachera', 160,
        desc: 'Arrachera con cebolla y asadero fundido, en platillo'),
    MenuItem('Texano', 150,
        desc: 'Res con cebolla, champiñones y queso fundido'),
    MenuItem('Alambre de res', 145,
        desc: 'Res con cebolla, chile chilaca y tomate, en platillo'),
    MenuItem('Master especial de res', 155,
        desc: 'Pastor y res con cebolla, chilaca, tomate y queso fundido'),
    MenuItem('Parrillada Master', 350,
        desc: 'Arrachera, master de puerco y alambre de res con papa asada '
            'y guacamole (para 2 personas)'),
    MenuItem('Pastor con queso', 120, desc: 'Pastor con queso fundido, en platillo'),
    MenuItem('Norteño', 150,
        desc: 'Res con cebolla, chile jalapeño y queso fundido'),
    MenuItem('Hawaiano', 120, desc: 'Pastor con piña, cebolla y jamón'),
    MenuItem('Tacos de asada en harina', 150, desc: '5 tacos y pepino picadito'),
  ]),
  MenuCategory('Gringas', [
    MenuItem('Gringa de res', 115,
        desc: 'Tortilla de harina y asadero rellena de res', choices: _res),
    MenuItem('Gringa de puerco', 100,
        desc: 'Tortilla de harina y asadero rellena de puerco',
        choices: _puerco),
    MenuItem('Gringa de arrachera', 130,
        desc: 'Tortilla de harina y asadero rellena de arrachera'),
    MenuItem('Sincronizada', 65,
        desc: 'Tortilla de harina, asadero, jamón y aguacate'),
  ]),
  MenuCategory('Tortas', [
    MenuItem('Torta de pastor', 80,
        desc: 'Pan con mantequilla, pastor con queso, lechuga, tomate y aguacate'),
    MenuItem('Torta de asada de puerco', 80,
        desc: 'Pan con mantequilla, asada con queso, lechuga, tomate y aguacate'),
    MenuItem('Torta de asada de res', 95,
        desc: 'Pan con mantequilla, asada con queso, lechuga, tomate y aguacate'),
    MenuItem('Torta master especial', 85,
        desc: 'Pan con mantequilla, master con queso, lechuga, tomate y aguacate'),
    MenuItem('Torta de jamón con queso', 65,
        desc: 'Pan con mantequilla, jamón con queso, lechuga, tomate y aguacate'),
    MenuItem('Torta especial (3 jamones) extra', 15,
        desc: 'Has tu torta especial por \$15'),
  ]),
  MenuCategory('Burritos', [
    MenuItem('Burrito de puerco', 48, choices: _puerco),
    MenuItem('Burrito de res', 65, choices: _res),
    MenuItem('Burrito de arrachera', 70),
    MenuItem('Burrito de jamón con queso', 50,
        desc: 'Jamón, queso, aguacate, lechuga y tomate'),
  ]),
  MenuCategory('Apaches', [
    MenuItem('Apache de puerco', 105,
        desc: 'Tortilla de harina, asadero y frijoles', choices: _puerco),
    MenuItem('Apache de res', 120,
        desc: 'Tortilla de harina, asadero y frijoles', choices: _res),
    MenuItem('Quesadilla de harina', 50, desc: 'Tortilla de harina y asadero'),
    MenuItem('Quesadilla de maíz', 20, desc: 'Tortilla de maíz y asadero'),
  ]),
  MenuCategory('Papas', [
    MenuItem('Papa asada sencilla', 75, desc: 'Con mantequilla y queso'),
    MenuItem('Papa asada de res', 130,
        desc: 'Con mantequilla, queso, res y tortillas de maíz', choices: _res),
    MenuItem('Papa asada de puerco', 115,
        desc: 'Con mantequilla, queso, puerco y tortillas de maíz',
        choices: _puerco),
    MenuItem('Papa asada de arrachera', 145,
        desc: 'Con mantequilla, queso, arrachera y tortilla de maíz'),
    MenuItem('Papa asada vegetariana', 100,
        desc: 'Con mantequilla, queso, cebolla, chilaca, tomate y champiñones'),
  ]),
  MenuCategory('Hamburguesas', [
    MenuItem('Hamburguesa sencilla', 65),
    MenuItem('Hamburguesa doble', 80),
    MenuItem('Hamburguesa especial', 75, desc: 'Carne y jamón (3 piezas)'),
  ]),
  MenuCategory('Bebidas', [
    MenuItem('Refresco en vidrio', 30),
    MenuItem('Refresco en lata', 35),
    MenuItem('Jugos', 30),
    MenuItem('Té', 35),
    MenuItem('Agua natural', 15),
    MenuItem('Café', 25),
    MenuItem('Limonada natural', 35),
    MenuItem('Limonada mineral', 40),
  ]),
  MenuCategory('Extras', [
    MenuItem('Ensalada', 50),
    MenuItem('Guacamole', 60),
    MenuItem('Salsa', 25),
    MenuItem('Frijoles charros (1/2)', 50),
  ]),
  MenuCategory('Combos', [
    MenuItem('Combo tortas', 170, desc: '2 tortas de pastor + refresco de lata'),
    MenuItem('Combo gringas', 210, desc: '2 gringas de pastor + refresco de lata'),
    MenuItem('Promo lunes: 2 órdenes de Master', 160),
    MenuItem('Promo miércoles: 2 órdenes de Pastor', 85),
    MenuItem('Litro para llevar', 280, choices: _puerco),
    MenuItem('Medio litro para llevar', 150, choices: _puerco),
  ]),
];
