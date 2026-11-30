import 'package:flutter/material.dart';

class CurrencyConverterView extends StatefulWidget {
  const CurrencyConverterView({super.key});

  @override
  State<CurrencyConverterView> createState() => _CurrencyConverterViewState();
}

class _CurrencyConverterViewState extends State<CurrencyConverterView> {
  static const _xafPerEur = 655.957;
  final _amountController = TextEditingController(text: '10');
  bool _eurToXaf = true;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double get _converted {
    final amount =
        double.tryParse(_amountController.text.trim().replaceAll(',', '.')) ??
        0;
    return _eurToXaf ? amount * _xafPerEur : amount / _xafPerEur;
  }

  @override
  Widget build(BuildContext context) {
    final source = _eurToXaf ? 'EUR' : 'XAF';
    final target = _eurToXaf ? 'XAF' : 'EUR';
    return Scaffold(
      appBar: AppBar(title: const Text('Convertisseur de devises')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(
            Icons.currency_exchange_rounded,
            size: 54,
            color: Color(0xFF167F9C),
          ),
          const SizedBox(height: 18),
          const Text(
            'Préparez votre budget au Gabon',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF18352A),
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 28),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Montant en $source',
              suffixText: source,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => setState(() => _eurToXaf = !_eurToXaf),
            icon: const Icon(Icons.swap_vert_rounded),
            label: Text('$source vers $target · Inverser'),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F1E9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  '${_converted.toStringAsFixed(_eurToXaf ? 0 : 2)} $target',
                  style: const TextStyle(
                    color: Color(0xFF145C43),
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Parité officielle fixe : 1 EUR = 655,957 XAF',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF53645A), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Le franc CFA d’Afrique centrale (XAF) est utilisé au Gabon. Les paiements par carte et les frais de change peuvent varier selon votre banque.',
            style: TextStyle(color: Color(0xFF77847B), height: 1.4),
          ),
        ],
      ),
    );
  }
}
