import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

class Aardbeving {
  final String plaats;
  final String magnitude;
  final String datum;
  final String type;

  Aardbeving(this.plaats, this.magnitude, this.datum, this.type);
}

class NederlandPagina extends StatefulWidget {
  const NederlandPagina({super.key});

  @override
  State<NederlandPagina> createState() => _NederlandPaginaState();
}

class _NederlandPaginaState extends State<NederlandPagina> {
  static const String _feedUrl =
      'https://rdsa.knmi.nl/abcws/event/query?format=rss&limit=30';

  List<Aardbeving> _aardbevingen = [];
  bool _laden = true;
  String? _fout;

  @override
  void initState() {
    super.initState();
    _haalAardbevingenOp();
  }

  Future<void> _haalAardbevingenOp() async {
    try {
      // Haalt info op
      final antwoord = await http.get(Uri.parse(_feedUrl));
      if (antwoord.statusCode != 200) {
        throw 'Er ging iets mis (code ${antwoord.statusCode})';
      }

      // De XML omzetten en elk item bekijken
      final document = XmlDocument.parse(antwoord.body);
      final items = document.findAllElements('item');

      List<Aardbeving> lijst = [];
      for (final item in items) {
        final titel = item.findElements('title').first.innerText;
        final beschrijving = item.findElements('description').first.innerText;

        bool isAardbeving = beschrijving.contains('Tektonisch') ||
            beschrijving.contains('Geinduceerd');
        bool isNederland = !titel.contains('(');

        if (isAardbeving && isNederland) {
          final delen = titel.split(', ');
          String datum = delen[0].split('-').reversed.join('-');
          String plaats = delen[1];
          String magnitude = delen[2].replaceAll('M=', '');
          String type = beschrijving.contains('Geinduceerd')
              ? 'Geïnduceerd'
              : 'Tektonisch';
          lijst.add(Aardbeving(plaats, magnitude, datum, type));
        }
      }
      setState(() {
        _aardbevingen = lijst;
        _laden = false;
      });
    } catch (e) {
      setState(() {
        _fout = e.toString();
        _laden = false;
      });
    }
  }
  Color _kleurVoorKracht(String magnitude) {
    double kracht = double.tryParse(magnitude) ?? 0;
    if (kracht >= 2.5) return Colors.red;
    if (kracht >= 1.5) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    if (_laden) {
      return const Center(child: CircularProgressIndicator());
    }
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Text(
              'Aardbevingen in Nederland',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              'De ${_aardbevingen.length} recentste in Nederland',
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _aardbevingen.length,
              itemBuilder: (context, nummer) {
                final beving = _aardbevingen[nummer];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      // linker vakje magnitude
                      Container(
                        width: 64,
                        height: 64,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _kleurVoorKracht(beving.magnitude),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          beving.magnitude,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // rechter vakje plaats datum type
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              beving.plaats,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              beving.datum,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              beving.type,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}