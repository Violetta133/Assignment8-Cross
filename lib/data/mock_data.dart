import '../models/menu_item.dart';

const imgLatte = 'assets/images/latte.jpg';
const imgEspresso = 'assets/images/espresso.jpg';
const imgCappuccino = 'assets/images/cappuccino.jpg';
const imgAmericano = 'assets/images/americano.jpg';
const imgFrappe1 = 'assets/images/frappe1.jpg';
const imgFrappe2 = 'assets/images/frappe2.jpg';
const imgIceLatte = 'assets/images/ice latte.jpg';
const imgIcedMac = 'assets/images/iced macchiato.jpg';

const kCategories = ['All', 'Hot', 'Cold', 'Frappe'];

const kAllMenu = [
  MenuItem(
    id: 'latte',
    name: 'Latte',
    price: '₸900',
    priceValue: 900,
    img: imgLatte,
    category: 'Hot',
    description:
        'Creamy espresso with steamed milk and light foam. A perfect balance of bold and smooth, crafted for those who love their coffee with a silky touch.',
  ),
  MenuItem(
    id: 'cappuccino',
    name: 'Cappuccino',
    price: '₸800',
    priceValue: 800,
    img: imgCappuccino,
    category: 'Hot',
    description:
        'Equal parts espresso, steamed milk and microfoam. A classic Italian favourite with a rich, velvety texture and strong espresso character.',
  ),
  MenuItem(
    id: 'americano',
    name: 'Americano',
    price: '₸750',
    priceValue: 750,
    img: imgAmericano,
    category: 'Hot',
    description:
        'Espresso diluted with hot water for a lighter brew. Clean, bold and straightforward — perfect for those who appreciate pure coffee flavour.',
  ),
  MenuItem(
    id: 'espresso',
    name: 'Espresso',
    price: '₸800',
    priceValue: 800,
    img: imgEspresso,
    category: 'Hot',
    description:
        'A concentrated shot brewed under pressure. Intense, aromatic and complex — the purest expression of coffee in a single small cup.',
  ),
  MenuItem(
    id: 'ice-latte',
    name: 'Ice Latte',
    price: '₸900',
    priceValue: 900,
    img: imgIceLatte,
    category: 'Cold',
    description:
        'Chilled espresso poured over ice with cold milk. Refreshing and smooth — a cool take on a beloved classic.',
  ),
  MenuItem(
    id: 'iced-macchiato',
    name: 'Iced Macchiato',
    price: '₸900',
    priceValue: 900,
    img: imgIcedMac,
    category: 'Cold',
    description:
        'Layers of cold milk, ice and a bold espresso shot. Visually stunning and deliciously contrasted — bold coffee meets creamy cold milk.',
  ),
  MenuItem(
    id: 'caramel-frappuccino',
    name: 'Caramel Frappuccino',
    price: '₸1000',
    priceValue: 1000,
    img: imgFrappe1,
    category: 'Frappe',
    description:
        'Blended espresso with caramel syrup, milk and ice. Sweet, rich and utterly indulgent — a dessert in a cup.',
  ),
  MenuItem(
    id: 'chocolate-frappuccino',
    name: 'Chocolate Frappuccino',
    price: '₸1000',
    priceValue: 1000,
    img: imgFrappe2,
    category: 'Frappe',
    description:
        'Rich chocolate blended with milk, ice and espresso. For chocolate lovers who want a coffee kick with their sweet treat.',
  ),
];

MenuItem? findItemById(String id) {
  try {
    return kAllMenu.firstWhere((m) => m.id == id);
  } catch (_) {
    return null;
  }
}

Future<List<MenuItem>> fetchMenuItems() async {
  await Future.delayed(const Duration(milliseconds: 600));
  return kAllMenu;
}
