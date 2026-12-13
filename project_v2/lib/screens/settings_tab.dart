import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/finance_store.dart';

class SettingsTab extends StatelessWidget {
  final FinanceStore store;

  const SettingsTab({required this.store, super.key});

  Future<void> _exportJson(BuildContext context) async {
    final jsonStr = store.exportJson();
    await Clipboard.setData(ClipboardData(text: jsonStr));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Резервная копия JSON скопирована в буфер обмена'),
      ),
    );
  }

  void _importJson(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Импорт из JSON'),
          content: TextField(
            controller: ctrl,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: 'Вставьте JSON резервной копии FinPulse...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                final ok = store.importJson(ctrl.text.trim());
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? 'Данные успешно восстановлены'
                          : 'Ошибка формата JSON',
                    ),
                  ),
                );
              },
              child: const Text('Импортировать'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Настройки и профиль',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        const Card(
          child: ListTile(
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: Color(0xFF0F766E),
              child: Text(
                'СТ',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              'Тигиев Сослан',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('FinPulse v2.0 • Зачётный проект по Flutter'),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Тёмная тема'),
            subtitle: const Text('Переключение оформления Material 3'),
            value: store.darkMode,
            onChanged: store.toggleDarkMode,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.upload_file_outlined),
                title: const Text('Экспорт данных в JSON'),
                subtitle: const Text('Скопировать резервную копию в буфер'),
                onTap: () => _exportJson(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.download_outlined),
                title: const Text('Импорт данных из JSON'),
                subtitle: const Text('Восстановить операции и лимиты'),
                onTap: () => _importJson(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.restore),
                title: const Text('Загрузить демо-данные'),
                subtitle: const Text('Заполнить приложение примерами операций'),
                onTap: () {
                  store.resetToDemo();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Демо-данные загружены')),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.delete_forever_outlined,
                  color: Colors.redAccent,
                ),
                title: const Text(
                  'Очистить все данные',
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () {
                  store.clearAll();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Все операции и лимиты удалены')),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
