import 'package:flutter/material.dart';
import '../barcode_service.dart';
import '../pantry_item.dart';
import '../pantry_store.dart';
import '../rules.dart';

/// Add form (item == null) or edit form (item != null).
class FormScreen extends StatefulWidget {
  final PantryStore store;
  final PantryItem? item;
  const FormScreen({super.key, required this.store, this.item});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateKey = GlobalKey<FormFieldState<DateTime>>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _barcode;

  bool _loading = false;
  String? _lookupMessage;
  bool _lookupIsError = false;

  bool get _isAdd => widget.item == null;

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _name = TextEditingController(text: i?.name ?? '');
    _price = TextEditingController(text: i == null ? '' : i.price.toStringAsFixed(2));
    _barcode = TextEditingController(text: i?.barcode ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _barcode.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    final code = _barcode.text.trim();
    if (code.isEmpty || validateBarcode(code) != null) {
      setState(() {
        _lookupMessage = 'Enter a barcode (digits only)';
        _lookupIsError = true;
      });
      return;
    }
    setState(() {
      _loading = true;
      _lookupMessage = null;
    });
    final r = await lookupBarcode(code);
    if (!mounted) return;
    setState(() {
      _loading = false;
      switch (r.status) {
        case LookupStatus.found:
          final n = r.name!;
          _name.text = n.length > 40 ? n.substring(0, 40) : n; // max 40 chars
          _lookupMessage = 'Name filled from barcode';
          _lookupIsError = false;
          break;
        case LookupStatus.notFound:
          _lookupMessage = 'Product not found';
          _lookupIsError = true;
          break;
        case LookupStatus.failed:
          _lookupMessage = 'No connection, try again';
          _lookupIsError = true;
          break;
      }
    });
  }

  Future<void> _save() async {
    // Nothing is saved until every field is valid.
    if (!_formKey.currentState!.validate()) return;
    final expiry = _dateKey.currentState!.value!;
    final item = PantryItem(
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      expiry: expiry,
      price: parsePrice(_price.text),
      barcode: _barcode.text.trim(),
    );
    if (_isAdd) {
      await widget.store.add(item);
    } else {
      await widget.store.update(item);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isAdd ? 'Add item' : 'Edit item')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: validateName,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _barcode,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Barcode (optional)'),
                    validator: validateBarcode,
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: FilledButton(
                    onPressed: _loading ? null : _lookup,
                    child: _loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Look up'),
                  ),
                ),
              ],
            ),
            if (_lookupMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _lookupMessage!,
                  style: TextStyle(
                    color: _lookupIsError
                        ? Theme.of(context).colorScheme.error
                        : Colors.green[800],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            FormField<DateTime>(
              key: _dateKey,
              initialValue: widget.item?.expiry,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (d) {
                if (d == null) return 'Choose an expiry date';
                final now = DateTime.now();
                if (_isAdd && daysLeft(d, now) < 0) {
                  return 'Expiry date cannot be in the past';
                }
                return null;
              },
              builder: (state) {
                return InkWell(
                  onTap: () async {
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: state.value ?? today,
                      firstDate: _isAdd ? today : DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) state.didChange(picked);
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Expiry date',
                      errorText: state.errorText,
                      suffixIcon: const Icon(Icons.calendar_today),
                    ),
                    child: Text(state.value == null
                        ? 'Tap to choose'
                        : formatDate(state.value!)),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Price ($currency)'),
              validator: validatePrice,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
