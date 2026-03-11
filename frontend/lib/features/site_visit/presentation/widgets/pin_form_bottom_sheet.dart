import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/pin_provider.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

const _kTrades = [
  'Civil',
  'Structural',
  'Electrical',
  'Plumbing',
  'HVAC',
  'Finishing',
  'Safety',
  'Other',
];

const _kObservationTypes = [
  'Defect',
  'Safety Hazard',
  'Rework Required',
  'Incomplete Work',
  'Approved',
  'Other',
];

const _kStatuses = ['Open', 'InProgress', 'Resolved'];

// ---------------------------------------------------------------------------
// Helper — show the sheet from anywhere
// ---------------------------------------------------------------------------

Future<void> showPinFormBottomSheet({
  required BuildContext context,
  required double normalizedX,
  required double normalizedY,
  required String siteVisitId,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => PinFormBottomSheet(
      normalizedX: normalizedX,
      normalizedY: normalizedY,
      siteVisitId: siteVisitId,
    ),
  );
}

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

class PinFormBottomSheet extends ConsumerStatefulWidget {
  final double normalizedX;
  final double normalizedY;
  final String siteVisitId;

  const PinFormBottomSheet({
    super.key,
    required this.normalizedX,
    required this.normalizedY,
    required this.siteVisitId,
  });

  @override
  ConsumerState<PinFormBottomSheet> createState() => _PinFormBottomSheetState();
}

class _PinFormBottomSheetState extends ConsumerState<PinFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _titleController = TextEditingController();
  final _assignedToController = TextEditingController();
  final _notesController = TextEditingController();

  // Dropdown state
  String _selectedTrade = _kTrades.first;
  String _selectedObservationType = _kObservationTypes.first;
  String _selectedStatus = _kStatuses.first;

  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _assignedToController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Submit
  // -------------------------------------------------------------------------

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final pin = await ref.read(pinProvider.notifier).createPin(
          x: widget.normalizedX,
          y: widget.normalizedY,
          title: _titleController.text.trim(),
          trade: _selectedTrade,
          observationType: _selectedObservationType,
          status: _selectedStatus,
          assignedTo: _assignedToController.text.trim().isEmpty
              ? null
              : _assignedToController.text.trim(),
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
          siteVisitId: widget.siteVisitId,
        );

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (pin != null) {
      Navigator.of(context).pop();
    } else {
      final error = ref.read(pinProvider).error ?? 'Failed to create pin.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // -------------------------------------------------------------------------
  // Build helpers
  // -------------------------------------------------------------------------

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required void Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(item.toString()),
            ),
          )
          .toList(),
      onChanged: _isSaving ? null : onChanged,
    );
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mq = MediaQuery.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: mq.viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header row
          Row(
            children: [
              Expanded(
                child: Text(
                  'New Pin',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              // Coordinate badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'x: ${widget.normalizedX.toStringAsFixed(3)}  '
                  'y: ${widget.normalizedY.toStringAsFixed(3)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Form
          Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  TextFormField(
                    controller: _titleController,
                    enabled: !_isSaving,
                    decoration: const InputDecoration(
                      labelText: 'Title *',
                      hintText: 'e.g. Crack in Column A3',
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Title is required'
                        : null,
                  ),
                  const SizedBox(height: 14),

                  // Trade
                  _buildDropdown<String>(
                    label: 'Trade',
                    value: _selectedTrade,
                    items: _kTrades,
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedTrade = v);
                    },
                  ),
                  const SizedBox(height: 14),

                  // Observation Type
                  _buildDropdown<String>(
                    label: 'Observation Type',
                    value: _selectedObservationType,
                    items: _kObservationTypes,
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => _selectedObservationType = v);
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  // Status
                  _buildDropdown<String>(
                    label: 'Status',
                    value: _selectedStatus,
                    items: _kStatuses,
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedStatus = v);
                    },
                  ),
                  const SizedBox(height: 14),

                  // Assigned To
                  TextFormField(
                    controller: _assignedToController,
                    enabled: !_isSaving,
                    decoration: const InputDecoration(
                      labelText: 'Assigned To',
                      hintText: 'Optional — name or team',
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 14),

                  // Notes
                  TextFormField(
                    controller: _notesController,
                    enabled: !_isSaving,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      hintText: 'Optional — additional details',
                      alignLabelWithHint: true,
                    ),
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Save button
          FilledButton(
            onPressed: _isSaving ? null : _submit,
            child: _isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Save Pin'),
          ),
        ],
      ),
    );
  }
}
