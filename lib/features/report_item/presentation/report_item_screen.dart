import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/report_item/presentation/providers/found_link_provider.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/draft_actions.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/handover_point_field.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/item_image_picker.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/item_information_form.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/report_submit_button.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/report_type_selector.dart';
import 'package:campus_lost/features/image_labelling/presentation/widgets/category_suggestion_section.dart';

class ReportItemScreen extends ConsumerStatefulWidget {
  const ReportItemScreen({super.key});

  @override
  ConsumerState<ReportItemScreen> createState() => _ReportItemScreenState();
}

class _ReportItemScreenState extends ConsumerState<ReportItemScreen> {
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int _lastFormRevision = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final message = ref.read(reportItemProvider.notifier).restoreLostPhoto();

      if (message != null && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    });
  }

  Future<void> _useLinkRequest() async {
    if (!mounted) return;

    final lost = ref.read(foundLinkRequestProvider);
    if (lost == null) return;
    ref.read(foundLinkRequestProvider.notifier).set(null);

    final started = await ref
        .read(reportItemProvider.notifier)
        .startFoundReport(lost);

    if (!mounted || started) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not start the report. Try again.')),
    );
  }

  Future<void> _submitReport() async {
    final report = ref.read(reportItemProvider);

    if (report.isSubmitting || report.isPickingImage) return;

    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please correct the errors in the form.')),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    final message = await ref.read(reportItemProvider.notifier).submitReport();

    if (!mounted || message == null) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final formRevision = ref.watch(
      reportItemProvider.select((state) => state.formRevision),
    );

    final isSubmitting = ref.watch(
      reportItemProvider.select((state) => state.isSubmitting),
    );

    final isLinked = ref.watch(
      reportItemProvider.select((state) => state.matchedItemId != null),
    );

    if (ref.watch(foundLinkRequestProvider) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _useLinkRequest());
    }

    // Recreate the Form when the provider is reset.
    if (formRevision != _lastFormRevision) {
      _lastFormRevision = formRevision;
      _formKey = GlobalKey<FormState>();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Report an Item'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Help reunite items with their owners.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              if (isLinked)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.link),
                            SizedBox(width: 12),
                            Expanded(child: Text('Linked to a lost report')),
                          ],
                        ),
                        TextButton(
                          onPressed: isSubmitting
                              ? null
                              : () => ref
                                    .read(reportItemProvider.notifier)
                                    .removeLink(),
                          child: const Text('Remove'),
                        ),
                      ],
                    ),
                  ),
                ),
              AbsorbPointer(
                absorbing: isSubmitting,
                child: const ReportTypeSelector(),
              ),
              const SizedBox(height: 24),
              Text(
                'Item Information',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              AbsorbPointer(
                absorbing: isSubmitting,
                child: const ItemInformationForm(),
              ),
              const SizedBox(height: 24),
              const ItemImagePicker(),
              const CategorySuggestionSection(),
              const SizedBox(height: 24),
              AbsorbPointer(
                absorbing: isSubmitting,
                child: const HandoverPointField(),
              ),
              if (isSubmitting &&
                  ref.watch(reportItemProvider).selectedImage != null)
                const Text('Uploading photo and saving report…'),
              const SizedBox(height: 32),
              ReportSubmitButton(
                isSubmitting: isSubmitting,
                onPressed: _submitReport,
              ),
              const SizedBox(height: 12),
              const DraftActions(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
