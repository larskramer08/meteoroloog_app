import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// alle types
class WereldAardbeving {
  final String plaats;
  final double magnitude;
  final String datum;
  final int diepte;

  WereldAardbeving(this.plaats, this.magnitude, this.datum, this.diepte);
}

class WereldPagina extends StatefulWidget {
  const WereldPagina({super.key});

  @override
  State<WereldPagina> createState() => _WereldPaginaState();
}
// apikey
class _WereldPaginaState extends State<WereldPagina> {
  static const String _feedUrl =
      'https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/4.5_day.geojson';

  List<WereldAardbeving> _aardbevingen = [];
  bool _laden = true;

  @override
  void initState() {
    super.initState();
    _haalAardbevingenOp();
  }
// zorgt ervoor dat het 2 digits zijn, dus bjiv 1,3/4,2/3,9.
  String _tweeCijfers(int getal) {
    return getal.toString().padLeft(2, '0');
  }

  Future<void> _haalAardbevingenOp() async {
    try {
      final antwoord = await http.get(Uri.parse(_feedUrl));
      if (antwoord.statusCode != 200) {
        throw 'Er ging iets mis (code ${antwoord.statusCode})';
      }

      final data = jsonDecode(antwoord.body);
      final features = data['features'] as List;

      List<WereldAardbeving> lijst = [];
      for (final beving in features) {
        final eigenschappen = beving['properties'];
        final coordinaten = beving['geometry']['coordinates'];
        double magnitude = (eigenschappen['mag'] as num?)?.toDouble() ?? 0;
        String plaats = eigenschappen['place'] ?? 'Onbekend';

        // zorgt voor de datum + tijd
        DateTime tijd =
        DateTime.fromMillisecondsSinceEpoch(eigenschappen['time']);
        String datum = '${_tweeCijfers(tijd.day)}-${_tweeCijfers(tijd.month)}-'
            '${tijd.year}  ${_tweeCijfers(tijd.hour)}:${_tweeCijfers(tijd.minute)}';
        int diepte = (coordinaten[2] as num).round();

        lijst.add(WereldAardbeving(plaats, magnitude, datum, diepte));
      }
      setState(() {
        _aardbevingen = lijst;
        _laden = false;
      });
    } catch (e) {
      setState(() {
        _laden = false;
      });
    }
  }

  // kleurcode
  Color _kleurVoorKracht(double magnitude) {
    if (magnitude >= 6) return Colors.red;
    if (magnitude >= 5) return Colors.orange;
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
              'Wereldwijd',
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
              '${_aardbevingen.length} aardbevingen met een magnitude van 4.5+ wereldwijd van afgelopen 24 uur',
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
                          beving.magnitude.toStringAsFixed(1),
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
                                fontSize: 18,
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
                              'Diepte: ${beving.diepte} km',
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