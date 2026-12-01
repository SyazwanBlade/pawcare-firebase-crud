import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/service_item.dart';
import '../theme/app_theme.dart';
import '../utils/service_catalog.dart';
import '../utils/validators.dart';

/// Opens the add/edit sheet. Returns the filled-in item, or null if cancelled.
Future<ServiceItem?> showServiceForm(BuildContext context, {ServiceItem? existing}) {
  return showModalBottomSheet<ServiceItem>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => _ServiceForm(existing: existing),
  );
}

class _ServiceForm extends StatefulWidget {
  final ServiceItem? existing;
  const _ServiceForm({this.existing});

  @override
  State<_ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<_ServiceForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _description =
      TextEditingController(text: widget.existing?.description);
  late final _price = TextEditingController(
      text: widget.existing == null
          ? ''
          : widget.existing!.price.toStringAsFixed(
              widget.existing!.price % 1 == 0 ? 0 : 2));
  late final _duration = TextEditingController(
      text: widget.existing?.durationMins.toString() ?? '');
  late String _icon = widget.existing?.iconKey ?? 'pets';
  late String _category = widget.existing?.category ?? 'Grooming';
  late bool _available = widget.existing?.available ?? true;

  bool get _isEdit => widget.existing != null;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _price.dispose();
    _duration.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(ServiceItem(
      id: widget.existing?.id ?? '',
      title: _title.text.trim(),
      description: _description.text.trim(),
      iconKey: _icon,
      category: _category,
      price: double.parse(_price.text.trim()),
      durationMins: int.parse(_duration.text.trim()),
      available: _available,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final catStyle = styleFor(_category);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.lavenderLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: catStyle.light,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(iconFor(_icon), color: catStyle.color, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(_isEdit ? 'Edit service' : 'New service',
                        style: text.headlineSmall),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLength: 40,
                validator: (v) => Validators.required(v, 'Service title'),
                decoration: const InputDecoration(
                  labelText: 'Service title',
                  hintText: 'e.g. Full Grooming Package',
                  prefixIcon: Icon(Icons.title),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 4,
                maxLength: 200,
                validator: (v) => Validators.required(v, 'Description'),
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'What does this service include?',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _price,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                      ],
                      validator: (v) {
                        final p = double.tryParse(v?.trim() ?? '');
                        if (p == null) return 'Enter a price';
                        if (p < 0) return 'Invalid';
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Price',
                        prefixText: 'RM ',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _duration,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) {
                        final d = int.tryParse(v?.trim() ?? '');
                        if (d == null || d <= 0) return 'Enter minutes';
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Duration',
                        suffixText: 'min',
                        prefixIcon: Icon(Icons.schedule),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Category', style: text.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kCategories.entries.map((e) {
                  final selected = e.key == _category;
                  return ChoiceChip(
                    label: Text(e.key),
                    avatar: Icon(e.value.icon,
                        size: 18,
                        color: selected ? Colors.white : e.value.color),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: e.value.color,
                    backgroundColor: e.value.light,
                    labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : AppColors.ink),
                    onSelected: (_) => setState(() => _category = e.key),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text('Icon', style: text.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: kServiceIcons.entries.map((e) {
                  final selected = e.key == _icon;
                  return Tooltip(
                    message: e.key,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => _icon = e.key),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: selected ? catStyle.color : catStyle.light,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(e.value,
                            color: selected ? Colors.white : catStyle.color),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Available for booking', style: text.titleMedium),
                subtitle: const Text('Paused services stay in your list'),
                value: _available,
                onChanged: (v) => setState(() => _available = v),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _save,
                icon: Icon(_isEdit ? Icons.save_outlined : Icons.add_rounded),
                label: Text(_isEdit ? 'Save changes' : 'Add service'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
