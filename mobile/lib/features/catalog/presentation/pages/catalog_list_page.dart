import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/catalog/presentation/cubit/catalog_list_cubit.dart';
import 'package:tarag/l10n/app_localizations.dart';

class CatalogListPage extends StatelessWidget {
  const CatalogListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CatalogListCubit>()..load(),
      child: const _CatalogListView(),
    );
  }
}

class _CatalogListView extends StatefulWidget {
  const _CatalogListView();

  @override
  State<_CatalogListView> createState() => _CatalogListViewState();
}

class _CatalogListViewState extends State<_CatalogListView> {
  final _scroll = ScrollController();
  String? _category;
  String? _difficulty;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!_scroll.hasClients) return;
    final cubit = context.read<CatalogListCubit>();
    if (cubit.state.nextCursor == null || cubit.state.loading) return;
    if (_scroll.position.extentAfter < 240) {
      cubit.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = TaragColors.of(context);
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          current.status == AuthStatus.unauthenticated &&
          previous.status != AuthStatus.unauthenticated,
      listener: (context, state) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRouter.auth,
          (_) => false,
        );
      },
      child: BlocListener<CatalogListCubit, CatalogListState>(
        listenWhen: (previous, current) =>
            previous.nextCursor != current.nextCursor ||
            previous.loading != current.loading ||
            previous.items.length != current.items.length,
        listener: (context, state) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _maybeLoadMore();
          });
        },
        child: Scaffold(
          backgroundColor: colors.bg,
          appBar: AppBar(
            title: Text(l10n.catalogTitle),
            actions: [
              BlocBuilder<AuthBloc, AuthState>(
                buildWhen: (previous, current) =>
                    previous.syncPending != current.syncPending,
                builder: (context, state) {
                  if (!state.syncPending) return const SizedBox.shrink();
                  return TextButton(
                    onPressed: () => context.read<AuthBloc>().add(
                      const AuthSyncRetryRequested(),
                    ),
                    child: Text(l10n.retrySync),
                  );
                },
              ),
              TextButton(
                onPressed: () => context.read<AuthBloc>().add(
                  const AuthSignOutRequested(),
                ),
                child: Text(l10n.signOut),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButton<String?>(
                        isExpanded: true,
                        value: _category,
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text(l10n.allCategories),
                          ),
                          for (final value in _categories)
                            DropdownMenuItem(
                              value: value,
                              child: Text(_categoryLabel(l10n, value)),
                            ),
                        ],
                        onChanged: (value) {
                          setState(() => _category = value);
                          context.read<CatalogListCubit>().setCategory(value);
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButton<String?>(
                        isExpanded: true,
                        value: _difficulty,
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text(l10n.allDifficulties),
                          ),
                          for (final value in _difficulties)
                            DropdownMenuItem(
                              value: value,
                              child: Text(_difficultyLabel(l10n, value)),
                            ),
                        ],
                        onChanged: (value) {
                          setState(() => _difficulty = value);
                          context.read<CatalogListCubit>().setDifficulty(value);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<CatalogListCubit, CatalogListState>(
                  builder: (context, state) {
                    return RefreshIndicator(
                      onRefresh: () =>
                          context.read<CatalogListCubit>().refresh(),
                      child: _body(context, state, l10n, colors),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    CatalogListState state,
    AppLocalizations l10n,
    TaragColors colors,
  ) {
    if (state.loading && state.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          Center(child: CircularProgressIndicator()),
        ],
      );
    }
    if (state.failure != null && state.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          Center(child: Text(_failureText(state.failure!, l10n))),
        ],
      );
    }
    if (state.empty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          Center(child: Text(l10n.catalogEmpty)),
        ],
      );
    }
    final showOffline =
        state.fromCache && !state.loading && state.failure == null;
    final failure = state.failure;
    final banner = failure != null
        ? _failureText(failure, l10n)
        : (showOffline ? l10n.offline : null);
    return ListView.builder(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: state.items.length + (banner != null ? 1 : 0),
      itemBuilder: (context, index) {
        if (banner != null && index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              banner,
              style: TextStyle(color: colors.inkMuted),
            ),
          );
        }
        final item = state.items[banner != null ? index - 1 : index];
        return _DestinationRow(destination: item);
      },
    );
  }
}

class _DestinationRow extends StatelessWidget {
  const _DestinationRow({required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(destination.name),
      onTap: () => Navigator.of(context).pushNamed(
        AppRouter.destination(destination.id),
      ),
    );
  }
}

const _categories = [
  'peak',
  'trail',
  'camp',
  'viewpoint',
  'waterfall',
  'landmark',
];
const _difficulties = ['minor', 'major', 'technical'];

String _categoryLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'peak' => l10n.peak,
    'trail' => l10n.trail,
    'camp' => l10n.camp,
    'viewpoint' => l10n.viewpoint,
    'waterfall' => l10n.waterfall,
    'landmark' => l10n.landmark,
    _ => value,
  };
}

String _difficultyLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'minor' => l10n.minor,
    'major' => l10n.major,
    'technical' => l10n.technical,
    _ => value,
  };
}

String _failureText(Failure failure, AppLocalizations l10n) {
  if (failure.code == 'offline') return l10n.offline;
  if (failure.code == 'timeout') return l10n.requestTimedOut;
  return failure.message;
}
