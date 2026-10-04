import 'package:flutter/material.dart';

import 'package:fluttericon/typicons_icons.dart';

class EditWorkingHourResult {
  final String startTime;
  final String endTime;
  final bool isActive;
  final String lunchBreak;
  final int breakDuration;
  final int slotDuration;
  final int slotGap;
  final int breakAfterSlots;

  EditWorkingHourResult({
    required this.startTime,
    required this.endTime,
    required this.isActive,
    required this.lunchBreak,
    required this.breakDuration,
    required this.slotDuration,
    required this.slotGap,
    required this.breakAfterSlots,
  });
}

class EditWorkingHourSheet extends StatefulWidget {
  final Map<String, dynamic> hour;
  final String dayName;
  final List<int> slotDurationOptions;
  final List<int> breakDurationOptions;
  final List<int> slotGapOptions;
  final List<int> breakAfterSlotsOptions;
  final void Function(EditWorkingHourResult result) onSave;
  final void Function(String message) onValidationError;

  const EditWorkingHourSheet({
    required this.hour,
    required this.dayName,
    required this.slotDurationOptions,
    required this.breakDurationOptions,
    required this.slotGapOptions,
    required this.breakAfterSlotsOptions,
    required this.onSave,
    required this.onValidationError,
  });

  @override
  State<EditWorkingHourSheet> createState() => _EditWorkingHourSheetState();
}

class _EditWorkingHourSheetState extends State<EditWorkingHourSheet> {
  late final TextEditingController startController;
  late final TextEditingController endController;
  late final TextEditingController lunchBreakController;
  late final TextEditingController slotDurationController;
  late final TextEditingController breakDurationController;
  late final TextEditingController slotGapController;
  late final TextEditingController breakAfterSlotsController;

  late bool isActive;
  late int slotDuration;
  late int breakDuration;
  late int slotGap;
  late int breakAfterSlots;

  @override
  void initState() {
    super.initState();
    final hour = widget.hour;

    startController = TextEditingController(
      text: hour['start_time'] ?? '09:00',
    );
    endController = TextEditingController(text: hour['end_time'] ?? '17:00');
    lunchBreakController = TextEditingController(
      text: hour['lunch_break'] ?? '13:00-14:00',
    );

    isActive = (hour['is_active'] ?? 1) == 1;
    slotDuration = hour['slot_duration'] ?? 30;
    breakDuration = hour['break_duration'] ?? 30;
    slotGap = hour['slot_gap'] ?? 10;
    breakAfterSlots = hour['break_after_slots'] ?? 4;

    slotDurationController = TextEditingController(
      text: slotDuration.toString(),
    );
    breakDurationController = TextEditingController(
      text: breakDuration.toString(),
    );
    slotGapController = TextEditingController(text: slotGap.toString());
    breakAfterSlotsController = TextEditingController(
      text: breakAfterSlots.toString(),
    );
  }

  @override
  void dispose() {
    startController.dispose();
    endController.dispose();
    lunchBreakController.dispose();
    slotDurationController.dispose();
    breakDurationController.dispose();
    slotGapController.dispose();
    breakAfterSlotsController.dispose();
    super.dispose();
  }

  void _onSavePressed() {
    final start = startController.text.trim();
    final end = endController.text.trim();
    final lunch = lunchBreakController.text.trim();

    if (start.isEmpty || end.isEmpty) {
      widget.onValidationError('لطفاً ساعت شروع و پایان را وارد کنید');
      return;
    }

    Navigator.pop(context);
    widget.onSave(
      EditWorkingHourResult(
        startTime: start,
        endTime: end,
        isActive: isActive,
        lunchBreak: lunch,
        breakDuration: breakDuration,
        slotDuration: slotDuration,
        slotGap: slotGap,
        breakAfterSlots: breakAfterSlots,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: const Center(
                    child: Icon(Typicons.clock, size: 48, color: Colors.blue),
                  ),
                ),
                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'تنظیم ساعات کاری ${widget.dayName}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                SwitchListTile(
                  title: const Text('وضعیت روز'),
                  subtitle: Text(isActive ? 'فعال ✅' : 'تعطیل ❌'),
                  value: isActive,
                  onChanged: (value) => setState(() => isActive = value),
                  secondary: Icon(
                    isActive ? Typicons.check_outline : Typicons.cancel,
                    color: isActive ? Colors.green : Colors.red,
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 16),

                const Text(
                  'ساعت کاری روز',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Flexible(
                      child: _buildTimeField(
                        controller: startController,
                        label: 'ساعت شروع',
                        icon: Typicons.play,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: _buildTimeField(
                        controller: endController,
                        label: 'ساعت پایان',
                        icon: Typicons.stop,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const Text(
                  'استراحت ناهار',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: lunchBreakController,
                  decoration: const InputDecoration(
                    labelText: 'زمان استراحت',
                    prefixIcon: Icon(Typicons.coffee, color: Colors.orange),
                    border: OutlineInputBorder(),
                    hintText: '13:00-14:00',
                  ),
                ),
                const SizedBox(height: 16),

                _buildDropdownField(
                  controller: slotDurationController,
                  value: slotDuration,
                  options: widget.slotDurationOptions,
                  label: '⏱️ مدت هر نوبت (مدت زمان هر مشتری)',
                  unit: 'دقیقه',
                  onChanged: (v) => setState(() => slotDuration = v ?? 30),
                ),
                const SizedBox(height: 16),

                _buildDropdownField(
                  controller: breakDurationController,
                  value: breakDuration,
                  options: widget.breakDurationOptions,
                  label: '☕ مدت هر استراحت (زمان استراحت بعد هر سرویس)',
                  unit: 'دقیقه',
                  onChanged: (v) => setState(() => breakDuration = v ?? 30),
                ),
                const SizedBox(height: 16),

                _buildDropdownField(
                  controller: slotGapController,
                  value: slotGap,
                  options: widget.slotGapOptions,
                  label: '⏳ فاصله بین نوبت‌ها (زمان آماده‌سازی سرویس بعدی)',
                  unit: 'دقیقه',
                  onChanged: (v) => setState(() => slotGap = v ?? 10),
                ),
                const SizedBox(height: 16),

                _buildDropdownField(
                  controller: breakAfterSlotsController,
                  value: breakAfterSlots,
                  options: widget.breakAfterSlotsOptions,
                  label: '🔄 بعد از نوبت چندم استراحت میکنی؟',
                  unit: 'سرویس بعد',
                  onChanged: (v) => setState(() => breakAfterSlots = v ?? 4),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _onSavePressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'ذخیره تغییرات',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // یک تابع مشترک برای هر دو نوع دراپ‌داون (slot/break/gap/afterSlots)
  Widget _buildDropdownField({
    required TextEditingController controller,
    required int value,
    required List<int> options,
    required String label,
    required String unit,
    required Function(int?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'مقدار را وارد کنید',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  suffixText: unit,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onChanged: (text) {
                  final intValue = int.tryParse(text);
                  if (intValue != null) onChanged(intValue);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<int>(
                value: options.contains(value) ? value : null,
                hint: const Text('انتخاب'),
                isExpanded: true,
                isDense: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
                items: options
                    .map(
                      (o) => DropdownMenuItem(
                        value: o,
                        child: Text(
                          '$o $unit',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (selected) {
                  if (selected != null) {
                    controller.text = selected.toString();
                    onChanged(selected);
                  }
                },
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'مقدار فعلی: $value $unit',
            style: TextStyle(
              fontSize: 12,
              color: Colors.blue.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: color),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        hintText: '09:00',
        suffixIcon: IconButton(
          icon: Icon(Typicons.clock, color: color),
          onPressed: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
              builder: (context, child) => Theme(
                data: ThemeData.light().copyWith(
                  colorScheme: ColorScheme.light(primary: color),
                ),
                child: child!,
              ),
            );
            if (picked != null) {
              final h = picked.hour.toString().padLeft(2, '0');
              final m = picked.minute.toString().padLeft(2, '0');
              controller.text = '$h:$m';
            }
          },
        ),
      ),
    );
  }
}
