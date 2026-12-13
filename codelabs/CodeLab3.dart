import 'package:flutter/material.dart';

// ----- GLOBAL VARIABLES -----
const Color mainColor = Color(0xFFFF5656);

final List<MountModel> mountItems = [
  MountModel(
    path:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3a/Mount_Elbrus_May_2008.jpg/640px-Mount_Elbrus_May_2008.jpg',
    name: 'Эльбрус',
    description:
        'Двуглавый стратовулкан на Кавказе, высочайшая вершина России и Европы (5642 м). Популярен среди альпинистов и горнолыжников круглый год.',
    location: 'Кавказ',
    rating: '4.9',
    price: '\$45',
    openHours: '24ч',
  ),
  MountModel(
    path:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a8/Kazbek_from_Stepantsminda.jpg/640px-Kazbek_from_Stepantsminda.jpg',
    name: 'Казбек',
    description:
        'Потенциально активный стратовулкан, самый восточный пятитысячник Кавказа (5033 м). Символ горной Осетии и один из красивейших маршрутов региона.',
    location: 'Северная Осетия',
    rating: '4.8',
    price: '\$35',
    openHours: '24ч',
  ),
  MountModel(
    path:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/1/12/Semeru.jpg/640px-Semeru.jpg',
    name: 'Mount Semeru',
    description:
        'Semeru is an active volcano in East Java, Indonesia. Located in the subduction zone, it is the highest mountain on the island of Java.',
    location: 'East Java',
    rating: '4.6',
    price: '\$12',
    openHours: '24hrs',
  ),
  MountModel(
    path:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/1/10/Vesuvius_from_plane.jpg/640px-Vesuvius_from_plane.jpg',
    name: 'Mount Vesuvius',
    description:
        'Mount Vesuvius is a somma-stratovolcano located on the Gulf of Naples in Campania, Italy, about 9 km east of Naples.',
    location: 'Italy',
    rating: '4.7',
    price: '\$18',
    openHours: '09-18',
  ),
  MountModel(
    path:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/0/04/PopoAmeca2zoom.jpg/640px-PopoAmeca2zoom.jpg',
    name: 'Mount Popocatépetl',
    description:
        'Active stratovolcano located in central Mexico. At 5,426 m it is the second highest peak in Mexico.',
    location: 'Mexico',
    rating: '4.5',
    price: '\$20',
    openHours: '24hrs',
  ),
];

final List<CategoryModel> categories = [
  CategoryModel(category: 'Горы', icon: Icons.terrain),
  CategoryModel(category: 'Леса', icon: Icons.park),
  CategoryModel(category: 'Пляжи', icon: Icons.beach_access),
  CategoryModel(category: 'Походы', icon: Icons.directions_walk),
];

// ----- MAIN METHOD -----
void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashPage(),
    ),
  );
}

// ----- PAGES -----
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (context) => const MountsApp()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: mainColor,
        child: Stack(
          children: [
            const Align(
              alignment: Alignment.center,
              child: Icon(Icons.terrain, color: Colors.white, size: 90),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.only(bottom: 80),
                child: const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MountsApp extends StatelessWidget {
  const MountsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Center(
          child: Icon(Icons.terrain, color: mainColor, size: 40),
        ),
        actions: const [SizedBox(width: 40, height: 40)],
        iconTheme: const IconThemeData(color: mainColor),
      ),
      drawer: Drawer(
        child: Container(
          padding: const EdgeInsets.all(30),
          color: mainColor,
          alignment: Alignment.bottomLeft,
          child: const Icon(Icons.terrain, color: Colors.white, size: 80),
        ),
      ),
      body: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppHeader(),
          AppSearch(),
          Expanded(child: AppMountListView()),
          AppCategoryList(),
          AppBottomBar(),
        ],
      ),
    );
  }
}

class DetailsPage extends StatelessWidget {
  final MountModel mount;

  const DetailsPage(this.mount, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    mount.path,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF3E4E5E), Color(0xFF1F2730)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.terrain,
                          color: Colors.white38,
                          size: 90,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.black.withAlpha(185),
                          ],
                          begin: Alignment.center,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 30,
                    left: 30,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mount.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          mount.location,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: AppBar(
                      elevation: 0,
                      backgroundColor: Colors.transparent,
                      iconTheme: const IconThemeData(color: Colors.white),
                      title: const Center(
                        child: Icon(Icons.terrain, color: Colors.white, size: 40),
                      ),
                      actions: [
                        Container(
                          margin: const EdgeInsets.only(right: 14),
                          child: const Icon(
                            Icons.pending,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                DetailsRatingBar(mount: mount),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'About ${mount.name}',
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          mount.description,
                          style: const TextStyle(fontSize: 13, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
                DetailsBottomActions(mount: mount),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ----- WIDGETS -----
class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 30, top: 18, right: 30),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: mainColor,
            child: Text(
              'СТ',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Тигиев Сослан',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                'Добро пожаловать',
                style: TextStyle(color: mainColor, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AppSearch extends StatelessWidget {
  const AppSearch({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Discover',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 25),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: Colors.grey),
                      SizedBox(width: 10),
                      Text('Search', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(left: 10),
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: mainColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.tune, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AppMountListView extends StatelessWidget {
  const AppMountListView({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: mountItems.length,
        itemBuilder: (context, index) {
          final MountModel currentMount = mountItems[index];

          return GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => DetailsPage(currentMount),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.all(10),
              width: 165,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: const Color(0xFF2D3436),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    currentMount.path,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF3E4E5E), Color(0xFF1F2730)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.terrain,
                          color: Colors.white38,
                          size: 54,
                        ),
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withAlpha(185),
                        ],
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentMount.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          currentMount.location,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class AppCategoryList extends StatelessWidget {
  const AppCategoryList({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Category',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'See More',
                style: TextStyle(
                  color: mainColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 100,
          margin: const EdgeInsets.only(left: 15),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final CategoryModel currentCategory = categories[index];

              return Container(
                width: 100,
                margin: const EdgeInsets.only(top: 10, right: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.grey.withAlpha(55),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(currentCategory.icon, color: mainColor),
                    const SizedBox(height: 6),
                    Text(
                      currentCategory.category,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class AppBottomBar extends StatefulWidget {
  const AppBottomBar({super.key});

  @override
  State<AppBottomBar> createState() => _AppBottomBarState();
}

class _AppBottomBarState extends State<AppBottomBar> {
  final List<AppBottomBarItem> barItems = [
    AppBottomBarItem(icon: Icons.home, label: 'Home', isSelected: true),
    AppBottomBarItem(icon: Icons.explore, label: 'Explore', isSelected: false),
    AppBottomBarItem(
      icon: Icons.turned_in_not,
      label: 'Tag',
      isSelected: false,
    ),
    AppBottomBarItem(
      icon: Icons.person_outline,
      label: 'Profile',
      isSelected: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 10,
            offset: Offset.zero,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(barItems.length, (index) {
          final AppBottomBarItem currentBarItem = barItems[index];

          if (currentBarItem.isSelected) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: mainColor,
              ),
              child: Row(
                children: [
                  Icon(currentBarItem.icon, color: Colors.white),
                  const SizedBox(width: 5),
                  Text(
                    currentBarItem.label,
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            );
          }

          return IconButton(
            icon: Icon(currentBarItem.icon, color: Colors.grey),
            onPressed: () {
              setState(() {
                for (final item in barItems) {
                  item.isSelected = item == currentBarItem;
                }
              });
            },
          );
        }),
      ),
    );
  }
}

class DetailsRatingBar extends StatelessWidget {
  final MountModel mount;

  const DetailsRatingBar({required this.mount, super.key});

  @override
  Widget build(BuildContext context) {
    final Map<String, String> ratingData = {
      'Rating': mount.rating,
      'Price': mount.price,
      'Open': mount.openHours,
    };

    return Container(
      padding: const EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: ratingData.entries.map((entry) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.withAlpha(55), width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  entry.key,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.value,
                  style: const TextStyle(
                    color: mainColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class DetailsBottomActions extends StatelessWidget {
  final MountModel mount;

  const DetailsBottomActions({required this.mount, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20, top: 10),
      child: Row(
        children: [
          Expanded(
            child: Material(
              borderRadius: BorderRadius.circular(15),
              color: mainColor,
              child: InkWell(
                borderRadius: BorderRadius.circular(15),
                highlightColor: Colors.white.withAlpha(50),
                splashColor: Colors.white.withAlpha(50),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Заявка на «${mount.name}» создана')),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(18),
                  child: const Text(
                    'Book Now',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(left: 10),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Colors.white,
              border: Border.all(color: mainColor, width: 2),
            ),
            child: const Icon(Icons.turned_in_not, color: mainColor, size: 25),
          ),
        ],
      ),
    );
  }
}

// ----- MODELS -----
class MountModel {
  final String path;
  final String name;
  final String location;
  final String description;
  final String rating;
  final String price;
  final String openHours;

  MountModel({
    this.path = '',
    this.name = '',
    this.location = '',
    this.description = '',
    this.rating = '4.6',
    this.price = '\$12',
    this.openHours = '24hrs',
  });
}

class CategoryModel {
  final String category;
  final IconData? icon;

  CategoryModel({this.category = '', this.icon});
}

class AppBottomBarItem {
  final IconData? icon;
  bool isSelected;
  final String label;

  AppBottomBarItem({this.icon, this.label = '', this.isSelected = false});
}
