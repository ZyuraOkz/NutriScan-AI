import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const NutriScanApp());
}

class NutriScanApp extends StatelessWidget {
  const NutriScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NutriScan AI',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF168B68),
        scaffoldBackgroundColor: const Color(0xFFF5F8F6),
      ),
      home: const HomeScreen(),
    );
  }
}

class Food {
  final String name;
  final double calories, protein, carbs, fat;
  final File image;

  Food({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.image,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final picker = ImagePicker();
  final foods = <Food>[];

  double get totalCalories =>
      foods.fold(0, (sum, f) => sum + f.calories);

  double get totalProtein =>
      foods.fold(0, (sum, f) => sum + f.protein);

  double get totalCarbs =>
      foods.fold(0, (sum, f) => sum + f.carbs);

  double get totalFat =>
      foods.fold(0, (sum, f) => sum + f.fat);

  Future<void> scanFood(ImageSource source) async {
    try {
      final photo = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (photo == null || !mounted) return;

      final name = TextEditingController();
      final calories = TextEditingController();
      final protein = TextEditingController();
      final carbs = TextEditingController();
      final fat = TextEditingController();

      final image = File(photo.path);

      await showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Konfirmasi Makanan'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    image,
                    height: 170,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),
                field(name, 'Nama makanan'),
                field(calories, 'Kalori (kcal)', true),
                field(protein, 'Protein (gram)', true),
                field(carbs, 'Karbohidrat (gram)', true),
                field(fat, 'Lemak (gram)', true),
                const SizedBox(height: 8),
                const Text(
                  'Isi estimasi nutrisi berdasarkan makanan '
                  'dan porsinya. AI belum terhubung.',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final c = double.tryParse(calories.text);
                final p = double.tryParse(protein.text);
                final cb = double.tryParse(carbs.text);
                final f = double.tryParse(fat.text);

                if (name.text.trim().isEmpty ||
                    c == null || p == null ||
                    cb == null || f == null ||
                    [c, p, cb, f].any(
                      (v) => !v.isFinite || v < 0,
                    )) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Periksa kembali semua data.'),
                    ),
                  );
                  return;
                }

                setState(() {
                  foods.add(Food(
                    name: name.text.trim(),
                    calories: c,
                    protein: p,
                    carbs: cb,
                    fat: f,
                    image: image,
                  ));
                });

                Navigator.pop(dialogContext);
              },
              child: const Text('Simpan makanan'),
            ),
          ],
        ),
      );

      name.dispose();
      calories.dispose();
      protein.dispose();
      carbs.dispose();
      fat.dispose();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuka gambar: $e')),
      );
    }
  }

  Widget field(
    TextEditingController controller,
    String label, [
    bool numeric = false,
  ]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget nutrient(String label, double value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value.toStringAsFixed(1) + ' g',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(label, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'NutriScan AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Ringkasan Hari Ini',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF168B68),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total energi tercatat',
                  style: TextStyle(color: Colors.white70),
                ),
                Text(
                  '${totalCalories.toStringAsFixed(0)} kcal',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Total dari makanan yang disimpan',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Makronutrisi',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(children: [
            nutrient('Protein', totalProtein),
            const SizedBox(width: 10),
            nutrient('Karbohidrat', totalCarbs),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            nutrient('Lemak', totalFat),
            const SizedBox(width: 10),
            nutrient('Makanan', foods.length.toDouble()),
          ]),
          const SizedBox(height: 25),
          const Text(
            'Riwayat Makanan',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (foods.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Text('Belum ada makanan dicatat.'),
              ),
            ),
          ...foods.map((food) => Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      food.image,
                      width: 55,
                      height: 55,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(food.name),
                  subtitle: Text(
                    '${food.calories.toStringAsFixed(0)} kcal',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      setState(() => foods.remove(food));
                    },
                  ),
                ),
              )),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => scanFood(ImageSource.camera),
            icon: const Icon(Icons.camera_alt),
            label: const Text('Ambil Foto Makanan'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 55),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => scanFood(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Pilih dari Galeri'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
        ],
      ),
    );
  }
}
