import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/formatting.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../notifications/notification_bell.dart';
import 'case_form_screen.dart';
import 'case_record.dart';
import 'cases_repository.dart';

/// Owner's cases tab: drafts (US-06) and sent cases.
class CasesScreen extends StatefulWidget {
  const CasesScreen({super.key});

  @override
  State<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends State<CasesScreen> {
  Key _key = UniqueKey();
  BuildContext? _tabsContext;

  Future<void> _open(String path) async {
    final result = await context.push<Object?>(path);
    if (!mounted) return;
    setState(() => _key = UniqueKey());
    // A case just sent is shown where it now is, under «المرسلة» (QA of 5 Dec).
    final tabs = _tabsContext;
    if (result == caseSent && tabs != null && tabs.mounted) DefaultTabController.of(tabs).animateTo(1);
  }

  Widget _list(List<CaseRecord> cases, {required bool drafts}) {
    if (cases.isEmpty) {
      return ListView(children: [
        const SizedBox(height: 80),
        EmptyState(
          icon: drafts ? Icons.edit_note : Icons.outbox_outlined,
          message: drafts ? l10n.cases.noDrafts : l10n.cases.noSentCases,
          action: FilledButton.tonalIcon(
            style: tonalButton,
            onPressed: () => _open('/cases/new'),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.cases.newCase),
          ),
        ),
      ]);
    }
    return ListView(padding: pagePadding(context, bottom: 96), children: [
      for (final (i, c) in cases.indexed)
        Entrance(
          index: i,
          child: ListCard(
            leading: Stack(clipBehavior: Clip.none, children: [
              SpeciesAvatar(c.animalSpecies, radius: 26),
              PositionedDirectional(
                bottom: -4,
                end: -4,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: drafts ? Palette.accentSoft : Palette.juniperSoft,
                    shape: BoxShape.circle,
                    border: Border.all(color: Palette.surface, width: 2),
                  ),
                  child: Icon(
                    drafts ? Icons.edit_note : Icons.assignment_outlined,
                    size: 14,
                    color: drafts ? Palette.accentDeep : Palette.juniper,
                  ),
                ),
              ),
            ]),
            title: c.animalName ?? '',
            subtitle: [
              if (c.caseNumber != null) c.caseNumber!,
              formatDayTime(c.submittedAt ?? c.createdAt),
              if ((c.description ?? '').isNotEmpty) c.description!,
            ].join('\n'),
            subtitleMaxLines: 3,
            onTap: () => _open(drafts ? '/cases/${c.id}/edit' : '/cases/${c.id}'),
          ),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Builder(builder: (tabsContext) {
          _tabsContext = tabsContext;
          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.common.tabMyCases),
              actions: const [NotificationBell()],
              bottom: PillTabBar(tabs: [Tab(text: l10n.cases.drafts), Tab(text: l10n.cases.sent)]),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _open('/cases/new'),
              icon: const Icon(Icons.add),
              label: Text(l10n.cases.newCase),
            ),
            body: AsyncView<(List<CaseRecord>, List<CaseRecord>)>(
              key: _key,
              load: () async {
                final repo = CasesRepository();
                return (await repo.mine(drafts: true), await repo.mine(drafts: false));
              },
              builder: (context, data, _) => TabBarView(children: [
                _list(data.$1, drafts: true),
                _list(data.$2, drafts: false),
              ]),
            ),
          );
        }),
      );
}
