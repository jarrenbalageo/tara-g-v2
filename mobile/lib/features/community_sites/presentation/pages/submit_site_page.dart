import 'dart:async';
import 'dart:math';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_filter_chips.dart';
import 'package:tarag/features/community_sites/domain/entities/community_submission.dart';
import 'package:tarag/features/community_sites/presentation/cubit/community_sites_cubit.dart';
import 'package:tarag/features/trip_rooms/presentation/cubit/trip_room_cubit.dart';
import 'package:tarag/features/trip_rooms/presentation/widgets/trip_room_widgets.dart';
import 'package:tarag/l10n/app_localizations.dart';

const _categories = [
  'peak',
  'trail',
  'camp',
  'viewpoint',
  'waterfall',
  'landmark',
];

const _regions = [
  'NCR',
  'CAR',
  'Region I',
  'Region II',
  'Region III',
  'Region IV-A',
  'MIMAROPA',
  'Region V',
  'Region VI',
  'NIR',
  'Region VII',
  'Region VIII',
  'Region IX',
  'Region X',
  'Region XI',
  'Region XII',
  'Region XIII',
  'BARMM',
];

typedef PickFile = Future<XFile?> Function();

// Android has no reliable GPX type, so allow any file and check it after.
Future<XFile?> _pickAnyFile() => openFile(
  acceptedTypeGroups: const [
    XTypeGroup(mimeTypes: ['*/*'], uniformTypeIdentifiers: ['public.data']),
  ],
);

class SubmitSitePage extends StatelessWidget {
  const SubmitSitePage({super.key, this.pickFile = _pickAnyFile});

  final PickFile pickFile;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CommunitySitesCubit>(),
      child: _SubmitSiteView(pickFile: pickFile),
    );
  }
}

class _SubmitSiteView extends StatefulWidget {
  const _SubmitSiteView({required this.pickFile});

  final PickFile pickFile;

  @override
  State<_SubmitSiteView> createState() => _SubmitSiteViewState();
}

class _SubmitSiteViewState extends State<_SubmitSiteView> {
  late final CommunitySitesCubit _cubit = context.read<CommunitySitesCubit>();
  final _scroll = ScrollController();
  final _name = TextEditingController();
  final _lat = TextEditingController();
  final _lng = TextEditingController();
  final _elevation = TextEditingController();
  final _registrationNote = TextEditingController();
  final _fees = TextEditingController();
  final _notes = TextEditingController();
  String _category = 'peak';
  String _region = 'CAR';
  String? _difficulty;
  String? _accessStatus;
  bool? _registrationRequired;
  bool? _guideRequired;
  GpxAttachment? _gpx;
  String? _idempotencyKey;
  bool _showErrors = false;
  String? _error;
  Timer? _debounce;
  Timer? _nearbyDebounce;

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final draft = await _cubit.readDraft();
    if (draft == null || !mounted) return;
    setState(() {
      _name.text = draft.name;
      _lat.text = draft.latitude;
      _lng.text = draft.longitude;
      _elevation.text = draft.elevation;
      _registrationNote.text = draft.registrationNote;
      _fees.text = draft.fees;
      _notes.text = draft.notes;
      _category = draft.category;
      _region = draft.region;
      _difficulty = draft.difficulty;
      _accessStatus = draft.accessStatus;
      _registrationRequired = draft.registrationRequired;
      _guideRequired = draft.guideRequired;
      _idempotencyKey = draft.idempotencyKey;
    });
    _checkNearby();
  }

  SubmissionDraft _currentDraft() => SubmissionDraft(
    name: _name.text,
    category: _category,
    region: _region,
    latitude: _lat.text,
    longitude: _lng.text,
    elevation: _elevation.text,
    notes: _notes.text,
    difficulty: _difficulty,
    registrationRequired: _registrationRequired,
    registrationNote: _registrationNote.text,
    guideRequired: _guideRequired,
    fees: _fees.text,
    accessStatus: _accessStatus,
    gpx: _gpx,
    idempotencyKey: _idempotencyKey ??= _newIdempotencyKey(),
  );

  void _onChanged() {
    if (_showErrors) setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _cubit.saveDraft(_currentDraft());
    });
  }

  void _onPlaceChanged() {
    _onChanged();
    _cubit.clearNearby();
    _nearbyDebounce?.cancel();
    _nearbyDebounce = Timer(const Duration(milliseconds: 400), _checkNearby);
  }

  double? get _latitude => _coordinate(_lat, 90);
  double? get _longitude => _coordinate(_lng, 180);

  double? _coordinate(TextEditingController controller, double limit) {
    final value = double.tryParse(controller.text.trim());
    return value != null && value.abs() <= limit ? value : null;
  }

  bool get _elevationValid {
    final text = _elevation.text.trim();
    if (text.isEmpty) return true;
    final value = int.tryParse(text);
    return value != null && value >= -500 && value <= 9000;
  }

  void _checkNearby() {
    final lat = _latitude;
    final lng = _longitude;
    if (lat == null || lng == null) return;
    _cubit.checkNearby(latitude: lat, longitude: lng, category: _category);
  }

  Future<void> _attachGpx() async {
    final l10n = AppLocalizations.of(context);
    try {
      final file = await widget.pickFile();
      if (file == null) return;
      final name = file.name.toLowerCase();
      final valid =
          (name.endsWith('.gpx') || name.endsWith('.xml')) &&
          await file.length() <= GpxAttachment.maxBytes;
      final bytes = valid ? await file.readAsBytes() : null;
      if (!mounted) return;
      setState(() {
        _error = bytes == null ? l10n.gpxInvalid : null;
        if (bytes != null) _gpx = GpxAttachment(name: file.name, bytes: bytes);
      });
    } catch (error, stackTrace) {
      debugPrint('SubmitSitePage._attachGpx: $error\n$stackTrace');
      if (mounted) setState(() => _error = l10n.gpxInvalid);
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    final placeValid =
        _name.text.trim().isNotEmpty && _latitude != null && _longitude != null;
    if (!placeValid || !_elevationValid) {
      setState(() => _showErrors = true);
      if (!placeValid) _scroll.jumpTo(0);
      return;
    }
    setState(() => _error = null);
    final (created, failure) = await _cubit.submit(_currentDraft());
    if (created != null) _debounce?.cancel();
    if (!mounted) return;
    if (created != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.submissionSent)));
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _error = failure == null ? null : tripFailureText(failure, l10n);
    });
  }

  @override
  void dispose() {
    // Keep the last edits when leaving before the timer fires.
    if (_debounce?.isActive ?? false) _cubit.saveDraft(_currentDraft());
    _debounce?.cancel();
    _nearbyDebounce?.cancel();
    _scroll.dispose();
    for (final controller in [
      _name,
      _lat,
      _lng,
      _elevation,
      _registrationNote,
      _fees,
      _notes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.submitSite)),
      bottomNavigationBar: _SubmitBar(error: _error, onSubmit: _submit),
      body: SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(
              _name,
              l10n.siteName,
              maxLength: 160,
              error: _name.text.trim().isEmpty ? l10n.requiredField : null,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _coordinateField(_lat, l10n.latitudeLabel, _latitude),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _coordinateField(
                    _lng,
                    l10n.longitudeLabel,
                    _longitude,
                  ),
                ),
              ],
            ),
            const _DuplicateWarning(),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey(_region),
              initialValue: _region,
              isExpanded: true,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: tripInputDecoration(colors, l10n.regionLabel),
              items: [
                for (final region in _regions)
                  DropdownMenuItem(value: region, child: Text(region)),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _region = value);
                _onChanged();
              },
            ),
            const SizedBox(height: 16),
            _field(
              _elevation,
              l10n.elevationLabel,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              error: _elevationValid ? null : l10n.invalidValue,
            ),
            const SizedBox(height: 24),
            _ChoiceGroup<String>(
              label: l10n.category,
              options: {
                for (final value in _categories)
                  value: catalogCategoryLabel(l10n, value),
              },
              icon: catalogCategoryIcon,
              selected: _category,
              onTap: (value) {
                setState(() => _category = value);
                _onPlaceChanged();
              },
            ),
            const SizedBox(height: 24),
            _ChoiceGroup<String>(
              label: l10n.difficulty,
              options: {
                for (final value in ['minor', 'major', 'technical'])
                  value: catalogDifficultyLabel(l10n, value),
              },
              selected: _difficulty,
              onTap: (value) => _choose(
                () => _difficulty = _difficulty == value ? null : value,
              ),
            ),
            const SizedBox(height: 24),
            TripRowGroup(
              children: [
                _ChoiceRow<String>(
                  label: l10n.accessStatus,
                  options: {
                    'open': l10n.statusOpen,
                    'closed': l10n.statusClosed,
                  },
                  selected: _accessStatus,
                  onTap: (value) => _choose(
                    () => _accessStatus = _accessStatus == value ? null : value,
                  ),
                ),
                _ChoiceRow<bool>(
                  label: l10n.registrationRequired,
                  options: {true: l10n.yesValue, false: l10n.noValue},
                  selected: _registrationRequired,
                  onTap: (value) => _choose(
                    () => _registrationRequired = _registrationRequired == value
                        ? null
                        : value,
                  ),
                ),
                _ChoiceRow<bool>(
                  label: l10n.guideRequired,
                  options: {true: l10n.yesValue, false: l10n.noValue},
                  selected: _guideRequired,
                  onTap: (value) => _choose(
                    () =>
                        _guideRequired = _guideRequired == value ? null : value,
                  ),
                ),
              ],
            ),
            if (_registrationRequired == true) ...[
              const SizedBox(height: 16),
              _field(
                _registrationNote,
                l10n.registrationDetails,
                maxLength: 500,
                multiline: true,
              ),
            ],
            const SizedBox(height: 16),
            _field(_fees, l10n.fees, maxLength: 500),
            const SizedBox(height: 16),
            _field(_notes, l10n.notesLabel, maxLength: 2000, multiline: true),
            const SizedBox(height: 16),
            TripRowGroup(
              children: [
                _GpxRow(
                  gpx: _gpx,
                  onAttach: _attachGpx,
                  onRemove: () => setState(() => _gpx = null),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _choose(VoidCallback change) {
    setState(change);
    _onChanged();
  }

  Widget _coordinateField(
    TextEditingController controller,
    String label,
    double? value,
  ) {
    final l10n = AppLocalizations.of(context);
    return _field(
      controller,
      label,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      onChanged: _onPlaceChanged,
      error: value != null
          ? null
          : controller.text.trim().isEmpty
          ? l10n.requiredField
          : l10n.invalidValue,
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    int? maxLength,
    bool multiline = false,
    VoidCallback? onChanged,
    String? error,
  }) {
    final colors = TaragColors.of(context);
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: colors.statusError),
    );
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      minLines: multiline ? 2 : 1,
      maxLines: multiline ? 5 : 1,
      inputFormatters: [
        if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
      ],
      onChanged: (_) => (onChanged ?? _onChanged)(),
      decoration: tripInputDecoration(colors, label).copyWith(
        errorText: _showErrors ? error : null,
        errorMaxLines: 2,
        errorStyle: TextStyle(color: colors.statusError),
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
      ),
    );
  }
}

class _SubmitBar extends StatelessWidget {
  const _SubmitBar({required this.error, required this.onSubmit});

  final String? error;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final busy = context.select((CommunitySitesCubit c) => c.state.busy);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bg,
        border: Border(top: BorderSide(color: colors.hairline)),
      ),
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null) ...[
              _IconText(
                icon: Icons.error_outline,
                text: error!,
                color: colors.statusError,
              ),
              const SizedBox(height: 12),
            ],
            FilledButton(
              onPressed: busy ? null : onSubmit,
              child: Text(AppLocalizations.of(context).submitSite),
            ),
          ],
        ),
      ),
    );
  }
}

class _DuplicateWarning extends StatelessWidget {
  const _DuplicateWarning();

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final nearby = context.select((CommunitySitesCubit c) => c.state.nearby);
    if (nearby.isEmpty) return const SizedBox.shrink();
    final site = nearby.first;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: _IconText(
        icon: Icons.warning_amber_outlined,
        text:
            '${AppLocalizations.of(context).possibleDuplicate}: '
            '${site.name} (${site.distanceM.round()} m)',
        color: colors.statusPending,
      ),
    );
  }
}

class _IconText extends StatelessWidget {
  const _IconText({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}

class _ChoiceGroup<T> extends StatelessWidget {
  const _ChoiceGroup({
    required this.label,
    required this.options,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T> onTap;
  final IconData Function(T value)? icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        _chips(options, selected, onTap, icon: icon),
      ],
    );
  }
}

class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyLarge),
            _chips(options, selected, onTap),
          ],
        ),
      ),
    );
  }
}

Widget _chips<T>(
  Map<T, String> options,
  T? selected,
  ValueChanged<T> onTap, {
  IconData Function(T value)? icon,
}) {
  return Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final MapEntry(:key, :value) in options.entries)
        CatalogFilterChip(
          icon: icon?.call(key),
          label: value,
          selected: selected == key,
          onTap: () => onTap(key),
        ),
    ],
  );
}

class _GpxRow extends StatelessWidget {
  const _GpxRow({
    required this.gpx,
    required this.onAttach,
    required this.onRemove,
  });

  final GpxAttachment? gpx;
  final VoidCallback onAttach;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final file = gpx;
    if (file == null) {
      return TripInfoRow(
        icon: Icons.upload_file_outlined,
        label: l10n.gpxAttach,
        onTap: onAttach,
      );
    }
    return Row(
      children: [
        Expanded(
          child: TripInfoRow(icon: Icons.route, label: file.name),
        ),
        IconButton(
          tooltip: l10n.gpxRemove,
          icon: const Icon(Icons.close),
          onPressed: onRemove,
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

String _newIdempotencyKey() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
      '${hex.substring(20, 32)}';
}
