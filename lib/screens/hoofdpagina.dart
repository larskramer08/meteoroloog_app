import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'nederland.dart';
import 'wereld.dart';

void main() {
  runApp(const WeerApp());
}

class WeerApp extends StatelessWidget {
  const WeerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HoofdPagina(),
    );
  }
}

// Hoofdpagina met navigatiebalk (statefulwidget)
class HoofdPagina extends StatefulWidget {
  const HoofdPagina({super.key});

  @override
  State<HoofdPagina> createState() => _HoofdPaginaState();
}

class _HoofdPaginaState extends State<HoofdPagina> {
  int _gekozenTab = 0;

  final List<Widget> _paginas = const [
    HomeTab(), //0
    NederlandPagina(), //1
    WereldPagina(), //2
  ];

  // navigatiebalk
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _paginas[_gekozenTab],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        currentIndex: _gekozenTab,
        onTap: (nummer) {
          setState(() {
            _gekozenTab = nummer;
          });
        },
        items: const [ //iconen nav
          BottomNavigationBarItem(icon: Icon(Icons.thunderstorm), label: 'Weer'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Aardbevingen Nederland'),
          BottomNavigationBarItem(icon: Icon(Icons.public), label: 'Wereldwijde aardbevingen'),
        ],
      ),
    );
  }
}

// Inhoud hoofdpagina
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}
// apikey
class _HomeTabState extends State<HomeTab> {
  static const String _apiSleutel = 'fff8fe8bda08e2622ab0451f0be60825';
  String _plaats = '';
  double? _temperatuur;

  @override
  void initState() {
    super.initState();
    _haalWeerOp();
  }
// foto kiezen en selecteren
  final ImagePicker _kiezer = ImagePicker();
  XFile? _foto;

  Future<void> _selecteerFoto() async {
    final foto = await _kiezer.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      imageQuality: 100,
    );
    if (foto == null) return;
    setState(() => _foto = foto);
  }

  Future<void> _deelFoto() async {
    if (_foto == null) return;
    try {
      await Share.shareXFiles([_foto!]);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delen mislukt: $e')),
      );
    }
  }
// temperatuur ophalen en toestemming voor locatie vragen
  Future<void> _haalWeerOp() async {
    try {
      bool locatieAan = await Geolocator.isLocationServiceEnabled();
      if (!locatieAan) {
        throw 'Zet je locatie aan';
      }
      LocationPermission toestemming = await Geolocator.checkPermission();
      if (toestemming == LocationPermission.denied) {
        toestemming = await Geolocator.requestPermission();
      }
      if (toestemming == LocationPermission.denied ||
          toestemming == LocationPermission.deniedForever) {
        throw 'Geen toestemming voor locatie';
      }
      Position positie = await Geolocator.getCurrentPosition();

      final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather'
            '?lat=${positie.latitude}&lon=${positie.longitude}'
            '&units=metric&lang=nl&appid=$_apiSleutel',
      );
      final antwoord = await http.get(url);

      final data = jsonDecode(antwoord.body);
      double temp = (data['main']['temp'] as num).toDouble();
      String plaats = data['name'];
      // temperatuur en plaats
      setState(() {
        _temperatuur = temp;
        _plaats = plaats;
      });
    } catch (e) {
      setState(() {
      });
    }
  }
  // laden
  @override
  Widget build(BuildContext context) {
    if (_temperatuur == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Toont de plaats en temperatuur als het binnen is
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _plaats,
            style: const TextStyle(color: Colors.white, fontSize: 32),
          ),
          Text(
            '${_temperatuur!.round()}°',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 100,
            ),
          ),
          ElevatedButton(
            onPressed: _selecteerFoto,
            child: Text(_foto == null ? 'Foto selecteren' : 'Andere foto kiezen'),
          ),
          if (_foto != null)
            ElevatedButton(
              onPressed: _deelFoto,
              child: const Text('Foto delen'),
            ),
        ],
      ),
    );
  }
}