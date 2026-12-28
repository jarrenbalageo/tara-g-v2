import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:tarag/features/catalog/presentation/cubit/catalog_list_cubit.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_filter_chips.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_header.dart';
import 'package:tarag/features/catalog/presentation/widgets/destination_card.dart';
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
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // ponytail: 220 keeps the first card tappable at 320x568 / 200%.
                const minListHeight = 220.0;
                final chromeMax = (constraints.maxHeight - minListHeight)
                    .clamp(0.0, constraints.maxHeight);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: chromeMax),
                      child: SingleChildScrollView(
                        child: _chrome(context, l10n),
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
                );
              },
            ),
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
    final muted = TextStyle(color: colors.inkMuted);
    if (state.loading && state.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          Center(
            child: CircularProgressIndicator(color: colors.inkMuted),
          ),
        ],
      );
    }
    if (state.failure != null && state.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          Center(
            child: Text(_failureText(state.failure!, l10n), style: muted),
          ),
        ],
      );
    }
    if (state.empty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          Center(child: Text(l10n.catalogEmpty, style: muted)),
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
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(banner, style: muted),
          );
        }
        final item = state.items[banner != null ? index - 1 : index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DestinationCard(
            destination: item,
            onTap: () => Navigator.of(context).pushNamed(
              AppRouter.destination(item.id),
            ),
          ),
        );
      },
    );
  }

  Widget _chrome(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CatalogHeader(
          primary: l10n.catalogTitlePrimary,
          secondary: l10n.catalogTitleSecondary,
        ),
        const SizedBox(height: 16),
        CatalogFilterChips(
          category: _category,
          difficulty: _difficulty,
          onCategory: (value) {
            setState(() => _category = value);
            context.read<CatalogListCubit>().setCategory(value);
          },
          onDifficulty: (value) {
            setState(() => _difficulty = value);
            context.read<CatalogListCubit>().setDifficulty(value);
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

String _failureText(Failure failure, AppLocalizations l10n) {
  if (failure.code == 'offline') return l10n.offline;
  if (failure.code == 'timeout') return l10n.requestTimedOut;
  return failure.message;
}
