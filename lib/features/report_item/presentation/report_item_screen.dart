import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/report_item/domain/report_photo_repository.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_photo_provider.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/handover_point_field.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/item_image_picker.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/item_information_form.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/report_submit_button.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/report_type_selector.dart';

class ReportItemScreen extends ConsumerStatefulWidget {
  const ReportItemScreen({super.key});

  @override
  ConsumerState<ReportItemScreen> createState() => _ReportItemScreenState();
}

class _ReportItemScreenState extends ConsumerState<ReportItemScreen> {
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int _lastFormRevision = 0;
  ItemReport? _pendingItem;
  String? _pendingPhotoPath;

  Future<void> _submitReport() async {
    final notifier = ref.read(reportItemProvider.notifier);
    final report = ref.read(reportItemProvider);

    if (report.isSubmitting || report.isPickingImage) return;

    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please correct the errors in the form.')),
      );
      return;
    }

    // A photo is mandatory when reporting a found item.
    if (report.reportType == ReportType.found && report.selectedImage == null) {
      notifier.setImageError('Please add a photo of the found item.');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a photo before continuing.')),
      );
      return;
    }

    // The report must be associated with an authenticated user.
    final user = ref.read(currentUserProvider);

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in before submitting a report.'),
        ),
      );
      return;
    }

    final category = report.category;

    // Defensive check in case the form validation is changed later.
    if (category == null) return;

    FocusScope.of(context).unfocus();
    notifier.setSubmitting(true);

    try {
      final items = ref.read(itemsProvider.notifier);
      final photos = ref.read(reportPhotoRepositoryProvider);
      var item = ItemReport(
        id: 'report-${newReportIdentifier()}',
        type: report.reportType,
        title: report.title.trim(),
        description: report.description.trim(),
        category: category,
        location: report.location.trim(),
        handoverPoint: report.reportType == ReportType.found
            ? report.handoverPoint.trim()
            : null,
        reporterId: user.id,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          DateTime.now().millisecondsSinceEpoch,
        ),
      );

      // Reuse a confirmed upload and report ID when retrying the same form.
      final pending = _pendingItem;
      if (pending != null &&
          _pendingPhotoPath == report.selectedImage?.path &&
          item.copyWith(
                id: pending.id,
                createdAt: pending.createdAt,
                imageUrl: pending.imageUrl,
              ) ==
              pending) {
        item = pending;
      } else {
        if (report.selectedImage != null) {
          final path = await photos.upload(user.id, report.selectedImage!);
          item = item.copyWith(imageUrl: path);
        }
        if (!mounted) return;
        _pendingItem = item;
        _pendingPhotoPath = report.selectedImage?.path;
      }

      if (!mounted) return;
      if (ref.read(currentUserProvider)?.id != user.id) {
        throw const PermissionException('Sign in again before submitting.');
      }
      await items.add(item);
      _pendingItem = null;
      _pendingPhotoPath = null;

      if (!mounted) return;

      notifier.reset();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your item report has been submitted successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is AppException
                ? describeFailure(error)
                : 'Unable to submit your report. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        notifier.setSubmitting(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formRevision = ref.watch(
      reportItemProvider.select((state) => state.formRevision),
    );

    final isSubmitting = ref.watch(
      reportItemProvider.select((state) => state.isSubmitting),
    );

    // Recreate the Form when the provider is reset.
    if (formRevision != _lastFormRevision) {
      _lastFormRevision = formRevision;
      _formKey = GlobalKey<FormState>();
      _pendingItem = null;
      _pendingPhotoPath = null;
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
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
