import 'package:hive/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TODO',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'ToDo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var collection;
  var box;
  var data = [];

  var update_id = null;
  var update_title;

  TextEditingController? controller_title = TextEditingController();

  @override
  void initState() {
    super.initState();
    on_read();
  }

  Future<void> on_read() async {
    collection = await BoxCollection.open('db', {'data'});
    box = await collection.openBox('data');
    data = await box.get('tasks') ?? [];
    // print(data);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('ToDo'),
      ),
      body: ListView(
        children: [
          for (var d in data)
            Row(
              children: [
                if (update_id != d['id']) ...[
                  Text('${d['title']}', style: const TextStyle(fontSize: 20)),
                  const Spacer(),
                  IconButton(
                    onPressed: () => on_update(d['id']),
                    icon: const Icon(Icons.edit),
                  ),
                  IconButton(
                    onPressed: () => on_delete(d['id']),
                    icon: const Icon(Icons.delete),
                  ),
                ] else ...[
                  Expanded(
                    child: TextField(
                      controller: controller_title,
                    ),
                  ),
                  IconButton(
                    onPressed: on_close,
                    icon: const Icon(Icons.close),
                  ),
                  IconButton(
                    onPressed: on_save,
                    icon: const Icon(Icons.check),
                  ),
                ],
                const SizedBox(width: 20),
              ],
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: on_create,
        child: const Icon(Icons.add),
      ),
    );
  }

  void on_create() {
    data.add({
      'id': DateTime.now().millisecondsSinceEpoch,
      'title': 'New ${DateTime.now().millisecondsSinceEpoch}',
    });
    box.put('tasks', data);
    setState(() {});
  }

  void on_delete(id) {
    data.removeWhere((e) => e['id'] == id);
    box.put('tasks', data);
    setState(() {});
  }

  void on_update(id) {
    //
    print(id);
    update_id = id;
    update_title = data.where((e) => e['id'] == id).first['title'];
    controller_title?.text = update_title;
    setState(() {});
  }

  void on_close() {
    update_id = null;
    setState(() {});
  }

  void on_save() {
    update_title = controller_title?.text;
    data.where((e) => e['id'] == update_id).first['title'] = update_title;
    box.put('tasks', data);
    update_id = null;
    setState(() {});
  }
}
