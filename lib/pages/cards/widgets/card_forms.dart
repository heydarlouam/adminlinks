import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CreateBankCardForm extends StatefulWidget {
  final Map<String, dynamic> bank;
  final int existingCount;
  final String initialFullname;
  final Future<void> Function({
    required String cardNumber,
    required String shabaNumber,
    required String fullname,
  })
  onSave;

  const CreateBankCardForm({
    super.key,
    required this.bank,
    required this.existingCount,
    required this.initialFullname,
    required this.onSave,
  });

  @override
  State<CreateBankCardForm> createState() => _CreateBankCardFormState();
}

class _CreateBankCardFormState extends State<CreateBankCardForm> {
  late final TextEditingController cardNumberController;
  late final TextEditingController shabaController;
  late final TextEditingController fullnameController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    cardNumberController = TextEditingController();
    shabaController = TextEditingController();
    fullnameController = TextEditingController(text: widget.initialFullname);
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    shabaController.dispose();
    fullnameController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('خطا: $message'), backgroundColor: Colors.red),
    );
  }

  Future<void> _handleSave() async {
    final cardNumber = cardNumberController.text.trim();
    final shaba = shabaController.text.trim();
    final fullname = fullnameController.text.trim();

    if (cardNumber.isEmpty) return _showError('لطفاً شماره کارت را وارد کنید');
    if (shaba.isEmpty) return _showError('لطفاً شماره شبا را وارد کنید');
    if (fullname.isEmpty) return _showError('لطفاً نام کامل را وارد کنید');

    setState(() => _isSaving = true);
    Navigator.pop(context);
    await widget.onSave(
      cardNumber: cardNumber,
      shabaNumber: shaba,
      fullname: fullname,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        if (widget.existingCount > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Center(
              child: Text(
                'تعداد کارت‌های این بانک: ${widget.existingCount}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ),
          ),
        TextField(
          controller: cardNumberController,
          decoration: const InputDecoration(
            labelText: 'شماره کارت',
            prefixIcon: Icon(Icons.credit_card, color: Colors.amber),
            border: OutlineInputBorder(),
            hintText: 'مثال: 6104-3386-8921-2872',
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: shabaController,
          decoration: const InputDecoration(
            labelText: 'شماره شبا',
            prefixIcon: Icon(Icons.badge, color: Colors.amber),
            border: OutlineInputBorder(),
            hintText: 'مثال: IR160120010000005060632627',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: fullnameController,
          decoration: const InputDecoration(
            labelText: 'نام کامل',
            prefixIcon: Icon(Icons.person, color: Colors.amber),
            border: OutlineInputBorder(),
            hintText: 'مثال: میلاد حیدرلو',
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('افزودن کارت', style: TextStyle(fontSize: 16)),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class EditBankCardForm extends StatefulWidget {
  final Map<String, dynamic> card;
  final Future<void> Function({
    required String cardNumber,
    required String shabaNumber,
    required String fullname,
  })
  onSave;
  final Future<void> Function() onDelete;

  const EditBankCardForm({
    super.key,
    required this.card,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<EditBankCardForm> createState() => _EditBankCardFormState();
}

class _EditBankCardFormState extends State<EditBankCardForm> {
  late final TextEditingController cardNumberController;
  late final TextEditingController shabaController;
  late final TextEditingController fullnameController;

  @override
  void initState() {
    super.initState();
    cardNumberController = TextEditingController(
      text: widget.card['card_number'] ?? '',
    );
    shabaController = TextEditingController(
      text: widget.card['shaba_number'] ?? '',
    );
    fullnameController = TextEditingController(
      text: widget.card['fullname'] ?? '',
    );
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    shabaController.dispose();
    fullnameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final cardNumber = cardNumberController.text.trim();
    if (cardNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطا: لطفاً شماره کارت را وارد کنید'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    Navigator.pop(context);
    await widget.onSave(
      cardNumber: cardNumber,
      shabaNumber: shabaController.text.trim(),
      fullname: fullnameController.text.trim(),
    );
  }

  Future<void> _handleDelete() async {
    Navigator.pop(context);
    await widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        TextField(
          controller: cardNumberController,
          decoration: const InputDecoration(
            labelText: 'شماره کارت',
            prefixIcon: Icon(Icons.credit_card, color: Colors.amber),
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: shabaController,
          decoration: const InputDecoration(
            labelText: 'شماره شبا',
            prefixIcon: Icon(Icons.badge, color: Colors.amber),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: fullnameController,
          decoration: const InputDecoration(
            labelText: 'نام کامل',
            prefixIcon: Icon(Icons.person, color: Colors.amber),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _handleSave,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('ذخیره تغییرات'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _handleDelete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('حذف'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
