import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/app_assets.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/data/models/company_contact.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/shared/chunky_button.dart';
import 'package:sprout/shared/chunky_card.dart';
import 'package:sprout/shared/mascot_bubble.dart';
import 'package:uuid/uuid.dart';

/// Searchable directory of saved OJT partner companies and contacts.
/// Uses [AppAssets.intySearching] for both header and empty search results.
class CompaniesScreen extends ConsumerStatefulWidget {
  const CompaniesScreen({super.key});

  @override
  ConsumerState<CompaniesScreen> createState() => _CompaniesScreenState();
}

class _CompaniesScreenState extends ConsumerState<CompaniesScreen> {
  final _searchController = TextEditingController();
  bool _savedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showAddCompanyDialog() async {
    final company = await showDialog<CompanyContact>(
      context: context,
      builder: (_) => const _AddCompanyDialog(),
    );

    if (company != null) {
      await ref.read(companiesProvider.notifier).addCompany(company);
    }
  }

  @override
  Widget build(BuildContext context) {
    final companies = ref.watch(companiesProvider);
    final query = _searchController.text.trim().toLowerCase();

    final filtered = companies.where((c) {
      if (_savedOnly && !c.isSaved) return false;
      if (query.isEmpty) return true;
      return c.name.toLowerCase().contains(query) ||
          c.industry.toLowerCase().contains(query) ||
          c.location.toLowerCase().contains(query) ||
          c.contactPerson.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Companies'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: _showAddCompanyDialog,
              icon: const Icon(Icons.add_rounded),
              tooltip: 'Add company',
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const MascotBubble(
            assetPath: AppAssets.intySearching,
            title: 'OJT Partner Directory',
            message:
                'Search saved companies, recruiter emails, and supervisor contacts all offline.',
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search by company, role, or city...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              FilterChip(
                selected: _savedOnly,
                onSelected: (v) {
                  HapticFeedback.selectionClick();
                  setState(() => _savedOnly = v);
                },
                label: const Text(
                  'Saved Only',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                selectedColor: AppColors.primarySoft,
                checkmarkColor: AppColors.primaryShadow,
              ),
              const Spacer(),
              Text(
                '${filtered.length} ${filtered.length == 1 ? 'company' : 'companies'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            ChunkyCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Image.asset(
                    AppAssets.intySearching,
                    width: 140,
                    height: 140,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No matching companies found!',
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Try a different keyword or add a new OJT contact with the + button.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...filtered.map(
              (company) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ChunkyCard(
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
                                  company.name,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  company.industry,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              ref
                                  .read(companiesProvider.notifier)
                                  .toggleSaved(company.id);
                            },
                            icon: Icon(
                              company.isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: company.isSaved
                                  ? AppColors.amberShadow
                                  : context.mutedText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.location_on_rounded,
                              size: 16, color: context.mutedText),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              company.location,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.person_rounded,
                              size: 16, color: context.mutedText),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${company.contactPerson}${company.contactEmail.isNotEmpty ? ' • ${company.contactEmail}' : ''}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      if (company.notes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          company.notes,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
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

class _AddCompanyDialog extends StatefulWidget {
  const _AddCompanyDialog();

  @override
  State<_AddCompanyDialog> createState() => _AddCompanyDialogState();
}

class _AddCompanyDialogState extends State<_AddCompanyDialog> {
  final _nameCtrl = TextEditingController();
  final _industryCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _industryCtrl.dispose();
    _locationCtrl.dispose();
    _contactCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty) return;
    Navigator.of(context).pop(
      CompanyContact(
        id: const Uuid().v4(),
        name: _nameCtrl.text.trim(),
        industry: _industryCtrl.text.trim().isEmpty
            ? 'Technology'
            : _industryCtrl.text.trim(),
        location: _locationCtrl.text.trim().isEmpty
            ? 'Hybrid'
            : _locationCtrl.text.trim(),
        contactPerson: _contactCtrl.text.trim().isEmpty
            ? 'HR Coordinator'
            : _contactCtrl.text.trim(),
        contactEmail: _emailCtrl.text.trim(),
        notes: 'Added to your OJT company list.',
        isSaved: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: context.cardBorder, width: 2),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Company Contact',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Company Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _industryCtrl,
              decoration: const InputDecoration(labelText: 'Industry / Role'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _locationCtrl,
              decoration: const InputDecoration(labelText: 'Location'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _contactCtrl,
              decoration:
                  const InputDecoration(labelText: 'HR / Mentor Contact'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 18),
            ChunkyButton(
              label: 'SAVE COMPANY',
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
