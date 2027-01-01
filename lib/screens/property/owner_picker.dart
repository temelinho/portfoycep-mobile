import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../models/owner.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/owners_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/paged_list_view.dart';
import '../../widgets/state_view.dart';
import '../../widgets/user_avatar.dart';
import '../owner/owner_sheet.dart';
import '../shared/add_button.dart';

/// Field of the property form that opens the owner records (K46).
class OwnerField extends StatelessWidget {
  const OwnerField({super.key, required this.owner, required this.onChanged});

  final Owner? owner;

  /// Null closes the field.
  final ValueChanged<Owner>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final owner = this.owner;

    return FormField<Owner>(
      // A new field for each choice, because it keeps its own value.
      key: ValueKey(owner?.id),
      initialValue: owner,
      validator: (owner) => owner == null ? 'Mal sahibi seçin.' : null,
      builder: (field) => Semantics(
        button: true,
        enabled: onChanged != null,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.control),
          onTap: onChanged == null
              ? null
              : () async {
                  final chosen = await showModalBottomSheet<Owner>(
                    context: context,
                    showDragHandle: true,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) => ChangeNotifierProvider(
                      create: (context) => OwnersProvider(
                        owners: context.read(),
                        scope: context.read<SessionProvider>().scope,
                      ),
                      child: const _OwnerPicker(),
                    ),
                  );
                  if (chosen != null) onChanged(chosen);
                },
          child: InputDecorator(
            isEmpty: owner == null,
            decoration: InputDecoration(
              labelText: 'Mal sahibi',
              prefixIcon: const Icon(Icons.key_outlined),
              suffixIcon: const Icon(Icons.expand_more),
              errorText: field.errorText,
              enabled: onChanged != null,
            ),
            // An empty field is as high as a filled one.
            child: Text(owner?.fullName ?? ''),
          ),
        ),
      ),
    );
  }
}

class _OwnerPicker extends StatelessWidget {
  const _OwnerPicker();

  @override
  Widget build(BuildContext context) {
    final owners = context.watch<OwnersProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;

    Future<void> add() async {
      final navigator = Navigator.of(context);
      final added = await OwnerSheet.show(context);
      if (added != null && context.mounted) navigator.pop(added);
    }

    return FractionallySizedBox(
      heightFactor: 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Mal sahibi seç',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (isOnline) AddButton(label: 'Yeni', onPressed: add),
              ],
            ),
          ),
          Expanded(
            child: StateView(
              state: owners.state,
              onRetry: owners.reload,
              emptyMessage: 'Henüz mal sahibi kaydı yok.',
              emptyIcon: Icons.key_outlined,
              builder: (context, items) => PagedListView(
                items: items,
                hasMore: owners.hasMore,
                onLoadMore: owners.loadMore,
                moreError: owners.moreError,
                onRefresh: owners.reload,
                itemBuilder: (context, owner) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: UserAvatar(fullName: owner.fullName, radius: 21),
                  title: Text(owner.fullName),
                  subtitle: Text(Formatters.phone(owner.phone)),
                  onTap: () => Navigator.of(context).pop(owner),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
