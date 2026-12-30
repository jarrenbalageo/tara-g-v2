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

class SubmitSitePage extends StatelessWidget {
  const SubmitSitePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CommunitySitesCubit>(),
      child: const _SubmitSiteView(),
    );
  }
}

class _SubmitSiteView extends StatefulWidget {
  const _SubmitSiteView();

  @override
  State<_SubmitSiteView> createState() => _SubmitSiteViewState();
}

class _SubmitSiteViewState extends State<_SubmitSiteView> {
  final _name = TextEditingController();
  final _lat = TextEditingController();
  final _lng = TextEditingController();
  final _elevation = TextEditingController();
  final _notes = TextEditingController();
  String _category = 'peak';
  String _region = 'CAR';
  String? _difficulty;
  String? _accessStatus;
  String? _error;

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final draft = await context.read<CommunitySitesCubit>().readDraft();
    if (draft == null || !mounted) return;
    setState(() {
      _name.text = draft.name;
      _lat.text = draft.latitude;
      _lng.text = draft.longitude;
      _elevation.text = draft.elevation;
      _notes.text = draft.notes;
      _category = draft.category;
      _region = draft.region;
      _difficulty = draft.difficulty;
      _accessStatus = draft.accessStatus;
    });
    _maybeCheckNearby();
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
    accessStatus: _accessStatus,
  );

  void _onChanged() {
    context.read<CommunitySitesCubit>().saveDraft(_currentDraft());
    _maybeCheckNearby();
  }

  void _maybeCheckNearby() {
    final lat = double.tryParse(_lat.text.trim());
    final lng = double.tryParse(_lng.text.trim());
    if (lat == null || lng == null) return;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return;
    context.read<CommunitySitesCubit>().checkNearby(
      latitude: lat,
      longitude: lng,
      category: _category,
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final lat = double.tryParse(_lat.text.trim());
    final lng = double.tryParse(_lng.text.trim());
    if (_name.text.trim().isEmpty || lat == null || lng == null) {
      setState(() => _error = l10n.fillRequiredFields);
      return;
    }
    setState(() => _error = null);
    final (created, failure) = await context.read<CommunitySitesCubit>().submit(
      _currentDraft(),
    );
    if (!mounted) return;
    if (created != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.submissionSent)));
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _error = failure == null ? null : tripFailureText(failure, l10n);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _lat.dispose();
    _lng.dispose();
    _elevation.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.submitSite)),
      body: BlocBuilder<CommunitySitesCubit, CommunitySitesState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            TextField(
              controller: _name,
              onChanged: (_) => _onChanged(),
              decoration: tripInputDecoration(colors, l10n.siteName),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _lat,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    onChanged: (_) => _onChanged(),
                    decoration: tripInputDecoration(colors, l10n.latitudeLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _lng,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    onChanged: (_) => _onChanged(),
                    decoration: tripInputDecoration(
                      colors,
                      l10n.longitudeLabel,
                    ),
                  ),
                ),
              ],
            ),
            if (state.nearby.isNotEmpty) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.statusPending),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_amber_outlined,
                        size: 20,
                        color: colors.statusPending,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${l10n.possibleDuplicate}: ${state.nearby.first.name} (${state.nearby.first.distanceM.round()} m)',
                          style: TextStyle(color: colors.statusPending),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final cat in _categories)
                  CatalogFilterChip(
                    label: catalogCategoryLabel(l10n, cat),
                    selected: _category == cat,
                    onTap: () {
                      setState(() => _category = cat);
                      _onChanged();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _region,
              decoration: tripInputDecoration(colors, l10n.regionLabel),
              items: [
                for (final r in _regions)
                  DropdownMenuItem(value: r, child: Text(r)),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _region = value);
                _onChanged();
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _elevation,
              keyboardType: TextInputType.number,
              onChanged: (_) => _onChanged(),
              decoration: tripInputDecoration(colors, l10n.elevationLabel),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 4,
              onChanged: (_) => _onChanged(),
              decoration: tripInputDecoration(colors, l10n.notesLabel),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final diff in ['minor', 'major', 'technical'])
                  CatalogFilterChip(
                    label: catalogDifficultyLabel(l10n, diff),
                    selected: _difficulty == diff,
                    onTap: () {
                      setState(
                        () => _difficulty = _difficulty == diff ? null : diff,
                      );
                      _onChanged();
                    },
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: colors.statusError)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: state.busy ? null : _submit,
              child: Text(l10n.submitSite),
            ),
          ],
        ),
      ),
    );
  }
}
