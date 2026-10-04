import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class EditFieldBottomSheet extends StatefulWidget {
  final String fieldKey;
  final String label;
  final String currentValue;
  final IconData icon;
  final TextInputType keyboardType;
  final int maxLines;
  final int? maxLength;
  final String? hintText;
  final bool isSwitch;
  final bool switchValue;
  final List<String>? chipOptions;
  final List<String>? selectedChips;
  final bool isMultiSelectChip;

  /// برای نمایش نام فارسی گزینه‌های chipSingle (مثل فونت‌ها).
  /// اگه لازم نداری، ندش - پیش‌فرض همون مقدار خام رو نشون می‌ده.
  final String Function(String value)? chipDisplayName;

  /// همون امضای _updateSingleField فعلی‌ات - بدون هیچ تغییری
  final Future<void> Function(String fieldKey, dynamic newValue) onSave;

  const EditFieldBottomSheet({
    super.key,
    required this.fieldKey,
    required this.label,
    required this.currentValue,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.maxLength,
    this.hintText,
    this.isSwitch = false,
    this.switchValue = false,
    this.chipOptions,
    this.selectedChips,
    this.isMultiSelectChip = false,
    this.chipDisplayName,
    required this.onSave,
  });

  /// باز کردن باتم‌شیت ویرایش فیلد با WoltModalSheet.
  ///
  /// از WoltModalSheet استفاده می‌کند (مانند کارت بانکی) تا هنگام باز شدن
  /// کیبورد، باتم‌شیت بالای کیبورد قرار بگیرد و فیلدها قابل مشاهده بمانند.
  static void show({
    required BuildContext context,
    required String fieldKey,
    required String label,
    required String currentValue,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? hintText,
    bool isSwitch = false,
    bool switchValue = false,
    List<String>? chipOptions,
    List<String>? selectedChips,
    bool isMultiSelectChip = false,
    String Function(String value)? chipDisplayName,
    required Future<void> Function(String fieldKey, dynamic newValue) onSave,
  }) {
    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 90,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF00796B), Color(0xFF004D40)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Center(child: Icon(icon, size: 44, color: Colors.white)),
            ),
            pageTitle: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش $label',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: EditFieldBottomSheet(
                      fieldKey: fieldKey,
                      label: label,
                      currentValue: currentValue,
                      icon: icon,
                      keyboardType: keyboardType,
                      maxLines: maxLines,
                      maxLength: maxLength,
                      hintText: hintText,
                      isSwitch: isSwitch,
                      switchValue: switchValue,
                      chipOptions: chipOptions,
                      selectedChips: selectedChips,
                      isMultiSelectChip: isMultiSelectChip,
                      chipDisplayName: chipDisplayName,
                      onSave: onSave,
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  @override
  State<EditFieldBottomSheet> createState() => _EditFieldBottomSheetState();
}

class _EditFieldBottomSheetState extends State<EditFieldBottomSheet> {
  // ✅ ساخته می‌شن فقط یک بار، در initState
  late final TextEditingController textController;
  late final FocusNode focusNode;

  late bool _switchValue;
  late String _singleChipValue;
  late List<String> _multiChipValues;

  bool _isSaving = false;

  bool get _isSingleChip =>
      widget.chipOptions != null &&
      widget.chipOptions!.isNotEmpty &&
      !widget.isMultiSelectChip;

  bool get _isMultiChip =>
      widget.chipOptions != null &&
      widget.chipOptions!.isNotEmpty &&
      widget.isMultiSelectChip;

  bool get _isPlainTextField =>
      !widget.isSwitch && !_isSingleChip && !_isMultiChip;

  @override
  void initState() {
    super.initState();

    textController = TextEditingController(text: widget.currentValue);
    focusNode = FocusNode();

    _switchValue = widget.switchValue;

    _singleChipValue = widget.selectedChips?.isNotEmpty == true
        ? widget.selectedChips!.first
        : (widget.chipOptions?.isNotEmpty == true
              ? widget.chipOptions!.first
              : '');

    _multiChipValues = List.from(widget.selectedChips ?? []);

    if (_isPlainTextField) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    // ✅ dispose واقعی - در نسخه‌ی قبلی FocusNode اصلاً dispose نمی‌شد
    textController.dispose();
    focusNode.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    dynamic valueToSave;

    if (widget.isSwitch) {
      valueToSave = _switchValue.toString();
    } else if (_isSingleChip) {
      valueToSave = _singleChipValue;
    } else if (_isMultiChip) {
      valueToSave = _multiChipValues;
    } else {
      final newValue = textController.text.trim();
      if (newValue.isEmpty && widget.fieldKey != 'bio') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('خطا: لطفاً مقدار را وارد کنید'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      valueToSave = newValue;
    }

    setState(() => _isSaving = true);

    Navigator.pop(context); // بستن بات‌شیت قبل از کار async روی صفحه‌ی اصلی
    await widget.onSave(widget.fieldKey, valueToSave);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.isSwitch)
            _buildSwitchField()
          else if (_isSingleChip)
            _buildSingleChipField()
          else if (_isMultiChip)
            _buildMultiChipField()
          else
            _buildTextField(),

          const SizedBox(height: 16),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildSwitchField() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      _switchValue ? '✅ فعال' : '❌ غیرفعال',
                      style: TextStyle(
                        fontSize: 14,
                        color: _switchValue ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _switchValue,
                onChanged: (value) => setState(() => _switchValue = value),
                activeColor: Colors.blue,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSingleChipField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'گزینه مورد نظر را انتخاب کنید:',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: widget.chipOptions!.map((chip) {
            final isSelected = _singleChipValue == chip;
            return FilterChip(
              label: Text(widget.chipDisplayName?.call(chip) ?? chip),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _singleChipValue = chip);
              },
              selectedColor: Colors.blue.shade100,
              backgroundColor: Colors.grey.shade50,
              side: BorderSide(
                color: isSelected ? Colors.blue.shade400 : Colors.grey.shade300,
                width: 1.5,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildMultiChipField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'گزینه‌های مورد نظر را انتخاب کنید:',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: widget.chipOptions!.map((chip) {
            final isSelected = _multiChipValues.contains(chip);
            return FilterChip(
              label: Text(chip),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    if (!_multiChipValues.contains(chip))
                      _multiChipValues.add(chip);
                  } else {
                    _multiChipValues.remove(chip);
                  }
                });
              },
              selectedColor: Colors.blue.shade100,
              backgroundColor: Colors.grey.shade50,
              side: BorderSide(
                color: isSelected ? Colors.blue.shade400 : Colors.grey.shade300,
                width: 1.5,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTextField() {
    return TextField(
      controller: textController,
      focusNode: focusNode,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: Icon(widget.icon, color: Colors.blue),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        hintText: widget.hintText ?? 'لطفاً ${widget.label} را وارد کنید',
        counterText: widget.maxLength != null ? null : '',
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      keyboardType: widget.keyboardType,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
      textDirection: TextDirection.rtl,
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text(
              '💾 ذخیره',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('لغو', style: TextStyle(fontSize: 16)),
          ),
        ),
      ],
    );
  }
}

enum EditFieldType {
  text,
  phone,
  multiline,
  switchField,
  chipSingle,
  chipMulti,
}

class EditFieldConfig {
  final String key;
  final String label;
  final String value;
  final IconData icon;
  final EditFieldType type;
  final int? maxLength;
  final String? hint;
  final List<String>? options;
  final bool? switchValue;

  EditFieldConfig({
    required this.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.type,
    this.maxLength,
    this.hint,
    this.options,
    this.switchValue,
  });

  String get displayValue {
    if (type == EditFieldType.switchField) {
      return switchValue == true ? 'فعال ✅' : 'غیرفعال ❌';
    }
    if (type == EditFieldType.chipSingle || type == EditFieldType.chipMulti) {
      return value.isNotEmpty ? value : 'انتخاب نشده';
    }
    return value.isNotEmpty ? value : 'خالی';
  }
}
