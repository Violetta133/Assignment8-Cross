import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../models/coffee_journal_entry.dart';
import '../providers.dart';
import '../utils/app_colors.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  Future<void> _showJournalDialog({
    CoffeeJournalEntry? entry,
  }) async {
    final noteController = TextEditingController(text: entry?.note ?? '');
    final formKey = GlobalKey<FormState>();
    final username = ref.read(authProvider).currentUsername ?? 'Guest';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: appBackground(context),
      builder: (context) {
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 110,
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry == null ? 'Add personal note' : 'Edit personal note',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: appTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: noteController,
                    minLines: 8,
                    maxLines: 12,
                    decoration: _fieldDecoration('Write your note'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Write a note';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) {
                          return;
                        }

                        final repo = ref.read(coffeeJournalRepositoryProvider);
                        final now = DateTime.now();
                        final noteText = noteController.text.trim();
                        final preview = noteText.replaceAll('\n', ' ');
                        final title = preview.length > 32
                            ? '${preview.substring(0, 32)}...'
                            : preview;

                        final draft = CoffeeJournalEntry(
                          id: entry?.id,
                          ownerUsername: entry?.ownerUsername ?? username,
                          coffeeId: entry?.coffeeId ?? 'personal-note',
                          coffeeName: entry?.coffeeName ?? 'Personal',
                          title: title,
                          note: noteText,
                          rating: entry?.rating ?? 0,
                          createdAt: entry?.createdAt ?? now,
                          updatedAt: now,
                        );

                        if (entry == null) {
                          await repo.insertEntry(draft);
                        } else {
                          await repo.updateEntry(draft);
                        }

                        ref.invalidate(allCoffeeJournalEntriesProvider);
                        ref.invalidate(
                          coffeeJournalEntriesProvider(draft.coffeeId),
                        );
                        if (entry != null && entry.coffeeId != draft.coffeeId) {
                          ref.invalidate(
                            coffeeJournalEntriesProvider(entry.coffeeId),
                          );
                        }

                        if (!mounted) {
                          return;
                        }

                        if (context.mounted) {
                          Navigator.of(context).pop();
                        }

                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(
                              entry == null
                                  ? 'Personal note saved.'
                                  : 'Personal note updated.',
                            ),
                            backgroundColor: kCaramel,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kEspresso,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child:
                          Text(entry == null ? 'Save note' : 'Update note'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _deleteJournalEntry(CoffeeJournalEntry entry) async {
    if (entry.id == null) {
      return;
    }

    await ref
        .read(coffeeJournalRepositoryProvider)
        .deleteEntry(entry.ownerUsername, entry.id!);
    ref.invalidate(allCoffeeJournalEntriesProvider);
    ref.invalidate(coffeeJournalEntriesProvider(entry.coffeeId));

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Personal note deleted.'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: appCard(context),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: kSand),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: kSand),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: kCaramel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final notesAsync = ref.watch(allCoffeeJournalEntriesProvider);
    final username = auth.currentUsername ?? 'Guest';
    final initials = username.isNotEmpty
        ? username.trim().substring(0, 1).toUpperCase()
        : 'G';

    return Scaffold(
      backgroundColor: appBackground(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Account',
          style: TextStyle(
            color: appTextPrimary(context),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: appSurface(context),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: appBorder(context)),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: kCaramel.withValues(alpha: 0.18),
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: kEspresso,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  username,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: appTextPrimary(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: appCard(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: appBorder(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Personal notes',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: appTextPrimary(context),
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: () => _showJournalDialog(),
                      style: FilledButton.styleFrom(
                        backgroundColor: kMilk,
                        foregroundColor: kEspresso,
                      ),
                      child: const Text('Add note'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                notesAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: CircularProgressIndicator(color: kCaramel),
                    ),
                  ),
                  error: (_, __) => const Text(
                    'Unavailable',
                    style: TextStyle(color: Colors.redAccent, height: 1.5),
                  ),
                  data: (entries) {
                    if (entries.isEmpty) {
                      return Text(
                        'No notes yet.',
                        style: TextStyle(
                          color: appTextSecondary(context),
                          height: 1.5,
                        ),
                      );
                    }

                    return Column(
                      children: [
                        for (final entry in entries)
                          _AccountJournalEntryCard(
                            entry: entry,
                            onEdit: () => _showJournalDialog(entry: entry),
                            onDelete: () => _deleteJournalEntry(entry),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () async {
                await ref.read(authProvider.notifier).logout();
                if (!context.mounted) return;
                context.go('/login');
              },
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: appCard(context),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFFFD4D4)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.logout_rounded, color: Colors.redAccent),
                    SizedBox(width: 12),
                    Text(
                      'Log out',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountJournalEntryCard extends StatelessWidget {
  const _AccountJournalEntryCard({
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

  final CoffeeJournalEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM yyyy, HH:mm');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appSurface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: appBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.note,
            style: TextStyle(
              color: appTextPrimary(context),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                formatter.format(entry.updatedAt),
                style: TextStyle(
                  color: appTextSecondary(context),
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, color: kCaramel),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
