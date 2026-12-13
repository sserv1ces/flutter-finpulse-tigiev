import 'package:flutter/material.dart';

// Кодлаб 4: Управление состоянием, поиск, фильтрация по категориям,
// избранное, бронирование туров и переключение вкладок.

const Color mainColor = Color(0xFFFF5656);

void main() {
  runApp(const MountsInteractiveApp());
}

class MountsInteractiveApp extends StatelessWidget {
  const MountsInteractiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mounts Explorer — Тигиев Сослан',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: mainColor),
      ),
      home: const SplashPage(),
    );
  }
}

// ----- MODELS & STATE -----
class MountModel {
  final String id;
  final String path;
  final String name;
  final String location;
  final String description;
  final String category;
  final double rating;
  final int priceUsd;
  final int altitudeMeters;

  const MountModel({
    required this.id,
    required this.path,
    required this.name,
    required this.location,
    required this.description,
    required this.category,
    required this.rating,
    required this.priceUsd,
    required this.altitudeMeters,
  });
}

class BookingRecord {
  final MountModel mount;
  final int travelers;
  final DateTime createdAt;

  const BookingRecord({
    required this.mount,
    required this.travelers,
    required this.createdAt,
  });

  int get totalUsd => mount.priceUsd * travelers;
}

class CategoryModel {
  final String key;
  final String label;
  final IconData icon;

  const CategoryModel({
    required this.key,
    required this.label,
    required this.icon,
  });
}

class MountsState extends ChangeNotifier {
  static const List<MountModel> catalog = [
    MountModel(
      id: 'elbrus',
      path:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3a/Mount_Elbrus_May_2008.jpg/640px-Mount_Elbrus_May_2008.jpg',
      name: 'Эльбрус',
      location: 'Кавказ',
      description:
          'Высочайшая вершина России и Европы (5642 м). Классический маршрут с юга подходит для подготовленных групп с гидом.',
      category: 'mountains',
      rating: 4.9,
      priceUsd: 45,
      altitudeMeters: 5642,
    ),
    MountModel(
      id: 'kazbek',
      path:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a8/Kazbek_from_Stepantsminda.jpg/640px-Kazbek_from_Stepantsminda.jpg',
      name: 'Казбек',
      location: 'Северная Осетия',
      description:
          'Знаменитый пятитысячник Кавказа (5033 м). Живописное Кармадонское ущелье, термальные источники и панорамы ледников.',
      category: 'mountains',
      rating: 4.8,
      priceUsd: 35,
      altitudeMeters: 5033,
    ),
    MountModel(
      id: 'tseyskoe',
      path:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/5/55/Tsey_gorge.jpg/640px-Tsey_gorge.jpg',
      name: 'Цейское ущелье',
      location: 'Северная Осетия',
      description:
          'Альпийские луга, хвойный лес и канатная дорога к Сказскому леднику. Отличный однодневный треккинг.',
      category: 'forest',
      rating: 4.9,
      priceUsd: 20,
      altitudeMeters: 2500,
    ),
    MountModel(
      id: 'semeru',
      path:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/1/12/Semeru.jpg/640px-Semeru.jpg',
      name: 'Mount Semeru',
      location: 'East Java',
      description:
          'Активный стратовулкан и высочайшая точка острова Ява в Индонезии. Входит в национальный парк Бромо-Тенгер-Семеру.',
      category: 'hiking',
      rating: 4.6,
      priceUsd: 25,
      altitudeMeters: 3676,
    ),
    MountModel(
      id: 'vesuvius',
      path:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/1/10/Vesuvius_from_plane.jpg/640px-Vesuvius_from_plane.jpg',
      name: 'Mount Vesuvius',
      location: 'Italy',
      description:
          'Легендарный вулкан на берегу Неаполитанского залива с видом на море и археологические Помпеи.',
      category: 'beach',
      rating: 4.7,
      priceUsd: 22,
      altitudeMeters: 1281,
    ),
  ];

  static const List<CategoryModel> categories = [
    CategoryModel(key: 'all', label: 'Все', icon: Icons.apps),
    CategoryModel(key: 'mountains', label: 'Горы', icon: Icons.terrain),
    CategoryModel(key: 'forest', label: 'Леса', icon: Icons.park),
    CategoryModel(key: 'hiking', label: 'Походы', icon: Icons.directions_walk),
    CategoryModel(key: 'beach', label: 'Побережье', icon: Icons.beach_access),
  ];

  String _query = '';
  String _selectedCategory = 'all';
  int _tabIndex = 0;
  final Set<String> _favoriteIds = {'elbrus', 'kazbek'};
  final List<BookingRecord> _bookings = [];

  String get query => _query;
  String get selectedCategory => _selectedCategory;
  int get tabIndex => _tabIndex;
  List<BookingRecord> get bookings => List.unmodifiable(_bookings);

  List<MountModel> get filteredMounts {
    final q = _query.trim().toLowerCase();
    return catalog.where((m) {
      final matchesCategory =
          _selectedCategory == 'all' || m.category == _selectedCategory;
      final matchesQuery = q.isEmpty ||
          m.name.toLowerCase().contains(q) ||
          m.location.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  List<MountModel> get favoriteMounts =>
      catalog.where((m) => _favoriteIds.contains(m.id)).toList();

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void selectCategory(String key) {
    _selectedCategory = key;
    notifyListeners();
  }

  void setTab(int index) {
    _tabIndex = index;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  void addBooking(MountModel mount, int travelers) {
    _bookings.insert(
      0,
      BookingRecord(
        mount: mount,
        travelers: travelers,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void removeBookingAt(int index) {
    if (index >= 0 && index < _bookings.length) {
      _bookings.removeAt(index);
      notifyListeners();
    }
  }
}

// ----- SPLASH -----
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const MountsApp()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainColor,
      body: Stack(
        children: [
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.terrain, color: Colors.white, size: 90),
                SizedBox(height: 12),
                Text(
                  'MOUNTS EXPLORER',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.only(bottom: 70),
              child: const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ----- MAIN APP -----
class MountsApp extends StatefulWidget {
  const MountsApp({super.key});

  @override
  State<MountsApp> createState() => _MountsAppState();
}

class _MountsAppState extends State<MountsApp> {
  final MountsState _state = MountsState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            iconTheme: const IconThemeData(color: mainColor),
            title: const Icon(Icons.terrain, color: mainColor, size: 38),
            centerTitle: true,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Center(
                  child: Badge(
                    isLabelVisible: _state.bookings.isNotEmpty,
                    label: Text('${_state.bookings.length}'),
                    child: IconButton(
                      icon: const Icon(Icons.luggage_outlined),
                      onPressed: () => _state.setTab(2),
                    ),
                  ),
                ),
              ),
            ],
          ),
          drawer: Drawer(
            child: Container(
              padding: const EdgeInsets.all(28),
              color: mainColor,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.terrain, color: Colors.white, size: 70),
                  SizedBox(height: 12),
                  Text(
                    'Тигиев Сослан',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Flutter Codelab #4',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          body: _buildBody(),
          bottomNavigationBar: _CustomBottomBar(
            currentIndex: _state.tabIndex,
            onSelect: _state.setTab,
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    switch (_state.tabIndex) {
      case 1:
        return _FavoritesView(state: _state);
      case 2:
        return _BookingsView(state: _state);
      case 3:
        return _ProfileView(state: _state);
      default:
        return _DiscoverView(state: _state);
    }
  }
}

class _DiscoverView extends StatelessWidget {
  final MountsState state;

  const _DiscoverView({required this.state});

  @override
  Widget build(BuildContext context) {
    final items = state.filteredMounts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: mainColor,
                child: Text(
                  'СТ',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Тигиев Сослан',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    'Куда отправимся сегодня?',
                    style: TextStyle(color: mainColor, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
          child: TextField(
            onChanged: state.setQuery,
            decoration: InputDecoration(
              hintText: 'Поиск вершины или региона...',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            scrollDirection: Axis.horizontal,
            itemCount: MountsState.categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = MountsState.categories[index];
              final selected = state.selectedCategory == cat.key;
              return ChoiceChip(
                selected: selected,
                selectedColor: mainColor,
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      cat.icon,
                      size: 16,
                      color: selected ? Colors.white : mainColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      cat.label,
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
                onSelected: (_) => state.selectCategory(cat.key),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: items.isEmpty
              ? const Center(
                  child: Text(
                    'Маршруты не найдены',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final mount = items[index];
                    return _MountCard(
                      mount: mount,
                      isFavorite: state.isFavorite(mount.id),
                      onToggleFavorite: () => state.toggleFavorite(mount.id),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                DetailsPage(mount: mount, state: state),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _MountCard extends StatelessWidget {
  final MountModel mount;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;

  const _MountCard({
    required this.mount,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 170,
        margin: const EdgeInsets.only(bottom: 14),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: const Color(0xFF2D3436),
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
                    colors: [Color(0xFF435568), Color(0xFF1F2730)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Icon(Icons.terrain, color: Colors.white30, size: 64),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black.withAlpha(190)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withAlpha(90),
                ),
                onPressed: onToggleFavorite,
                icon: Icon(
                  isFavorite ? Icons.bookmark : Icons.bookmark_border,
                  color: isFavorite ? mainColor : Colors.white,
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mount.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${mount.location} • ${mount.altitudeMeters} м',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: mainColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '\$${mount.priceUsd}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailsPage extends StatelessWidget {
  final MountModel mount;
  final MountsState state;

  const DetailsPage({required this.mount, required this.state, super.key});

  void _openBookingDialog(BuildContext context) {
    int travelers = 1;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Бронирование: ${mount.name}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Выберите количество участников:'),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: travelers > 1
                            ? () => setDialogState(() => travelers--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text(
                        '$travelers',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: travelers < 10
                            ? () => setDialogState(() => travelers++)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Итого: \$${mount.priceUsd * travelers}',
                    style: const TextStyle(
                      color: mainColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Отмена'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: mainColor),
                  onPressed: () {
                    state.addBooking(mount, travelers);
                    Navigator.of(dialogContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Маршрут «${mount.name}» забронирован ($travelers чел.)',
                        ),
                      ),
                    );
                  },
                  child: const Text('Подтвердить'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final fav = state.isFavorite(mount.id);
        return Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(36),
                    bottomRight: Radius.circular(36),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        mount.path,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const ColoredBox(
                          color: Color(0xFF2D3436),
                          child: Center(
                            child: Icon(
                              Icons.terrain,
                              color: Colors.white38,
                              size: 90,
                            ),
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withAlpha(190),
                            ],
                            begin: Alignment.center,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 24,
                        right: 24,
                        bottom: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mount.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              mount.location,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 18,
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
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _StatTile('Рейтинг', '${mount.rating}'),
                          _StatTile('Цена', '\$${mount.priceUsd}'),
                          _StatTile('Высота', '${mount.altitudeMeters} м'),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'О маршруте',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text(
                            mount.description,
                            style: const TextStyle(fontSize: 14, height: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: mainColor,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () => _openBookingDialog(context),
                              child: const Text('Забронировать'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: mainColor, width: 2),
                              padding: const EdgeInsets.all(14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => state.toggleFavorite(mount.id),
                            child: Icon(
                              fav ? Icons.bookmark : Icons.bookmark_border,
                              color: mainColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatTile(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.withAlpha(60), width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: mainColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoritesView extends StatelessWidget {
  final MountsState state;

  const _FavoritesView({required this.state});

  @override
  Widget build(BuildContext context) {
    final favs = state.favoriteMounts;
    if (favs.isEmpty) {
      return const Center(
        child: Text(
          'Список избранного пуст',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: favs.length,
      itemBuilder: (context, index) {
        final mount = favs[index];
        return _MountCard(
          mount: mount,
          isFavorite: true,
          onToggleFavorite: () => state.toggleFavorite(mount.id),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DetailsPage(mount: mount, state: state),
              ),
            );
          },
        );
      },
    );
  }
}

class _BookingsView extends StatelessWidget {
  final MountsState state;

  const _BookingsView({required this.state});

  @override
  Widget build(BuildContext context) {
    final bookings = state.bookings;
    if (bookings.isEmpty) {
      return const Center(
        child: Text(
          'Пока нет бронирований.\nОткройте маршрут и нажмите «Забронировать».',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 15),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: bookings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final b = bookings[index];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: mainColor,
              child: Icon(Icons.terrain, color: Colors.white),
            ),
            title: Text(b.mount.name),
            subtitle: Text(
              '${b.mount.location} • ${b.travelers} чел. • \$${b.totalUsd}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => state.removeBookingAt(index),
            ),
          ),
        );
      },
    );
  }
}

class _ProfileView extends StatelessWidget {
  final MountsState state;

  const _ProfileView({required this.state});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: mainColor,
                child: Text(
                  'СТ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Тигиев Сослан',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Курс: Мобильная разработка (Flutter)',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.bookmark, color: mainColor),
              title: const Text('Избранных маршрутов'),
              trailing: Text(
                '${state.favoriteMounts.length}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.luggage, color: mainColor),
              title: const Text('Активных бронирований'),
              trailing: Text(
                '${state.bookings.length}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const _CustomBottomBar({
    required this.currentIndex,
    required this.onSelect,
  });

  static const _items = [
    (Icons.home, 'Главная'),
    (Icons.bookmark, 'Избранное'),
    (Icons.luggage, 'Поездки'),
    (Icons.person_outline, 'Профиль'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(22),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_items.length, (index) {
          final item = _items[index];
          final selected = index == currentIndex;
          if (selected) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: mainColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(item.$1, color: Colors.white, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    item.$2,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }
          return IconButton(
            icon: Icon(item.$1, color: Colors.grey),
            onPressed: () => onSelect(index),
          );
        }),
      ),
    );
  }
}
