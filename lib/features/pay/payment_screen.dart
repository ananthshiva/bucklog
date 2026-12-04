import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/routes.dart';
import '../../core/domain/budget.dart';
import '../../core/domain/models.dart';
import '../../core/format/dates.dart';
import '../../core/money/money.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/tag_widgets.dart';
import '../../services/upi/payment_handoff.dart';
import 'domain/tag_suggestion.dart';
import 'domain/upi_qr.dart';
import 'pay_flow.dart';
import 'payment_form.dart';
import 'scan_screen.dart';
import 'upi_app_picker.dart';
import 'widgets/camera_panel.dart';

/// Paying someone back for a share of a bill they paid.
class PayBack {
  const PayBack({
    required this.shareId,
    required this.amountPaise,
    required this.note,
  });
  final int shareId;
  final int amountPaise;
  final String note;
}

class PaymentScreenArgs {
  const PaymentScreenArgs._(
    this.mode, {
    this.qr,
    this.location,
    this.paymentId,
    this.payBack,
  });

  /// Scan and pay.
  const PaymentScreenArgs.pay({
    required UpiQr qr,
    Future<GeoPoint?>? location,
    PayBack? payBack,
  }) : this._(
         PaymentFormMode.pay,
         qr: qr,
         location: location,
         payBack: payBack,
       );

  /// Record a past or cash payment.
  const PaymentScreenArgs.record() : this._(PaymentFormMode.record);

  /// Edit a saved payment.
  const PaymentScreenArgs.edit(int paymentId)
    : this._(PaymentFormMode.edit, paymentId: paymentId);

  final PaymentFormMode mode;
  final UpiQr? qr;
  final Future<GeoPoint?>? location;
  final int? paymentId;
  final PayBack? payBack;
}

/// The payment screen: payee, amount, tags (+ budget warning), comment,
/// camera panel, place, and Pay (or Save). Only the amount is required.
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.args});
  final PaymentScreenArgs args;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  late final PaymentFormController _form;
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late final TextEditingController _payee;
  final _amountFocus = FocusNode();
  bool _busy = false;

  /// True once the payment row owns the photo (saved), so it isn't deleted
  /// when the screen closes.
  bool _photoCommitted = false;
  String? _initialPhoto;

  PaymentFormMode get _mode => widget.args.mode;

  @override
  void initState() {
    super.initState();
    _form = PaymentFormController(
      mode: _mode,
      now: ref.read(clockProvider)(),
      qr: widget.args.qr,
    );
    _amount = TextEditingController(text: _form.amountText);
    _note = TextEditingController();
    _payee = TextEditingController(text: _form.payeeName);
    _form.addListener(_onForm);
    _initialise();
  }

  void _onForm() => setState(() {});

  Future<void> _initialise() async {
    final repo = ref.read(paymentsRepoProvider);
    if (_mode == PaymentFormMode.edit) {
      final p = await repo.get(widget.args.paymentId!);
      if (!mounted || p == null) return;
      _form.load(p);
      _initialPhoto = p.photoPath;
      _amount.text = _form.amountText;
      _note.text = _form.note;
      _payee.text = _form.payeeName;
      return;
    }
    final back = widget.args.payBack;
    if (back != null) {
      _form.setPayBack(
        shareId: back.shareId,
        amountPaise: back.amountPaise,
        note: back.note,
      );
      _amount.text = _form.amountText;
      _note.text = _form.note;
    }
    final qr = widget.args.qr;
    if (qr != null) await _suggestFor(qr.payeeVpa, qr.merchantCode);
    final location = widget.args.location;
    if (location != null) {
      _form.setLocationStatus(LocationStatus.capturing);
      final point = await location;
      if (!mounted) return;
      final label = point == null ? null : await repo.nearbyPlaceLabel(point);
      if (!mounted) return;
      _form.setLocation(point, placeLabel: label);
    }
  }

  Future<void> _suggestFor(String? vpa, String? merchantCode) async {
    final repo = ref.read(paymentsRepoProvider);
    final tags = await ref.read(tagsRepoProvider).active();
    final payee = vpa == null ? null : await repo.payeeByVpa(vpa);
    if (!mounted) return;
    if (payee != null && _form.payeeName.isEmpty) {
      _form.setPayeeName(payee.displayName);
      _payee.text = payee.displayName;
    }
    _form.suggestTag(
      suggestTagId(
        payeeLastTagId: payee?.lastTagId,
        merchantCode: merchantCode,
        tagIdByName: {for (final t in tags) t.name.toLowerCase(): t.id},
        activeTagIds: {for (final t in tags) t.id},
      ),
    );
  }

  @override
  void dispose() {
    _form.removeListener(_onForm);
    final photo = _form.photoPath;
    if (!_photoCommitted && photo != null && photo != _initialPhoto) {
      // Taken here but never saved.
      ref.read(photoStoreProvider).delete(photo);
    }
    _form.dispose();
    _amount.dispose();
    _note.dispose();
    _payee.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------ submit

  Future<void> _pay({
    bool chooseApp = false,
    bool openAppInstead = false,
  }) async {
    if (!_form.canSubmit || _busy) {
      if (!_form.hasValidAmount) _amountFocus.requestFocus();
      return;
    }
    HapticFeedback.selectionClick();
    final choice = await resolveUpiApp(context, ref, forceAsk: chooseApp);
    if (choice == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final policy = ref.read(handoffPolicyProvider);
      final request = HandoffRequest(
        payeeVpa: _form.payeeVpa!,
        payeeName: _form.displayPayeeName,
        amountPaise: _form.amountPaise!,
        qr: _form.qr,
        app: choice.app,
      );
      final handoff = openAppInstead && choice.app != null
          ? policy.fallbackFor(request)
          : policy.primaryFor(request);
      // Saved as pending before leaving, so nothing is lost if Bucklog is
      // closed while the UPI app is open.
      final id = await ref
          .read(paymentsRepoProvider)
          .create(
            _form.toDraft(
              status: PaymentStatus.pending,
              upiApp: choice.app?.package,
              handoff: handoff.method.id,
            ),
          );
      _photoCommitted = true;
      if (!mounted) return;
      final outcome = await runHandoff(
        context,
        ref,
        paymentId: id,
        request: request,
        handoff: handoff,
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      switch (outcome) {
        case PayOutcome.paid:
          context.pushReplacement(Routes.paid(id));
        case PayOutcome.pending:
          context.pop();
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Saved in Pending. Confirm it when you know.'),
            ),
          );
        case PayOutcome.discarded:
          context.pop();
          messenger.showSnackBar(
            const SnackBar(content: Text('Payment discarded')),
          );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (!_form.canSubmit || _busy) {
      if (!_form.hasValidAmount) _amountFocus.requestFocus();
      return;
    }
    setState(() => _busy = true);
    final repo = ref.read(paymentsRepoProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (_mode == PaymentFormMode.edit) {
        final original = _form.original!;
        await repo.update(original.id, _form.toDraft(status: original.status));
        _photoCommitted = true;
        if (_initialPhoto != null && _initialPhoto != _form.photoPath) {
          await ref.read(photoStoreProvider).delete(_initialPhoto);
        }
        if (mounted) context.pop();
        messenger.showSnackBar(const SnackBar(content: Text('Changes saved')));
      } else {
        final id = await repo.create(
          _form.toDraft(status: PaymentStatus.confirmed),
        );
        _photoCommitted = true;
        if (mounted) context.pop();
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Saved ${formatRupees(_form.amountPaise!)} to ${_form.displayPayeeName}',
            ),
            action: SnackBarAction(
              label: 'View',
              onPressed: () =>
                  rootNavigatorKey.currentContext?.push(Routes.payment(id)),
            ),
          ),
        );
      }
    } on ArgumentError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('${e.message}')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scanPayee() async {
    final qr = await context.push<UpiQr>(Routes.scan, extra: ScanPurpose.pick);
    if (qr == null || !mounted) return;
    _form.setQr(qr);
    _payee.text = _form.payeeName.isEmpty ? qr.payeeVpa : _form.payeeName;
    if (_form.payeeName.isEmpty) _form.setPayeeName(qr.payeeVpa);
    _amount.text = _form.amountText;
    await _suggestFor(qr.payeeVpa, qr.merchantCode);
  }

  Future<void> _addCurrentLocation() async {
    _form.setLocationStatus(LocationStatus.capturing);
    final point = await ref.read(locationServiceProvider).capture();
    if (!mounted) return;
    final label = point == null
        ? null
        : await ref.read(paymentsRepoProvider).nearbyPlaceLabel(point);
    if (!mounted) return;
    _form.setLocation(point, placeLabel: label);
    if (point == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Couldn\'t get your location')),
      );
    }
  }

  Future<void> _namePlace() async {
    final controller = TextEditingController(text: _form.placeLabel ?? '');
    final label = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Name this place'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g. Office canteen'),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (label != null) _form.setPlaceLabel(label);
  }

  Future<void> _pickDateTime() async {
    final now = ref.read(clockProvider)();
    final date = await showDatePicker(
      context: context,
      initialDate: _form.paidAt,
      firstDate: DateTime(2016),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_form.paidAt),
    );
    if (!mounted) return;
    final t = time ?? TimeOfDay.fromDateTime(_form.paidAt);
    var picked = DateTime(date.year, date.month, date.day, t.hour, t.minute);
    if (picked.isAfter(now)) picked = now;
    _form.setPaidAt(picked);
  }

  // ------------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).value;
    final tags = ref.watch(activeTagsProvider).value ?? const <Tag>[];
    final photoOn = settings?.photoOnPayment ?? true;
    final title = switch (_mode) {
      PaymentFormMode.pay => null,
      PaymentFormMode.record => 'Add payment',
      PaymentFormMode.edit => 'Edit payment',
    };
    if (_mode == PaymentFormMode.edit && _form.original == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        title: title == null ? null : Text(title),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Space.page,
            0,
            Space.page,
            Space.xxl,
          ),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            if (_mode == PaymentFormMode.pay)
              _PayeeHeader(form: _form)
            else
              _PayeeField(controller: _payee, form: _form, onScan: _scanPayee),
            const SizedBox(height: Space.xl),
            _AmountField(
              controller: _amount,
              focusNode: _amountFocus,
              form: _form,
              autofocus: _mode != PaymentFormMode.edit && !_form.amountLocked,
            ),
            const SizedBox(height: Space.xl),
            _TagsSection(form: _form, tags: tags),
            _BudgetWarningLine(form: _form, tags: tags),
            const SizedBox(height: Space.lg),
            TextField(
              controller: _note,
              onChanged: _form.setNote,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 280,
              buildCounter: (
                _, {
                required currentLength,
                required isFocused,
                maxLength,
              }) => null,
              decoration: const InputDecoration(
                hintText: 'What was it for? (optional)',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            if (_mode != PaymentFormMode.pay) ...[
              const SizedBox(height: Space.lg),
              _RecordDetails(
                form: _form,
                onPickDate: _pickDateTime,
                onAddLocation: _addCurrentLocation,
                onNamePlace: _namePlace,
              ),
            ],
            if (photoOn || _form.photoPath != null) ...[
              const SizedBox(height: Space.lg),
              CameraPanel(
                photoPath: _form.photoPath,
                onPhoto: (path) {
                  final old = _form.photoPath;
                  _form.setPhoto(path);
                  if (old != null && old != _initialPhoto) {
                    ref.read(photoStoreProvider).delete(old);
                  }
                },
                allowGallery: _mode != PaymentFormMode.pay,
              ),
            ],
            if (_mode == PaymentFormMode.pay) ...[
              const SizedBox(height: Space.md),
              _PlaceLine(form: _form, onTap: _namePlace),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _BottomBar(
        mode: _mode,
        form: _form,
        busy: _busy,
        onPay: () => _pay(),
        onChooseApp: () => _pay(chooseApp: true),
        onOpenApp: () => _pay(openAppInstead: true),
        onSave: _save,
      ),
    );
  }
}

// ------------------------------------------------------------------ sections

class _PayeeHeader extends StatelessWidget {
  const _PayeeHeader({required this.form});
  final PaymentFormController form;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final name = form.displayPayeeName;
    return Row(
      children: [
        PayeeAvatar(name: name, merchant: form.isMerchant, size: 52),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: context.text.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      form.payeeVpa ?? '',
                      style: context.text.bodySmall?.copyWith(
                        color: c.inkMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  StatusPill(
                    label: form.isMerchant ? 'Shop' : 'Person',
                    color: c.inkMuted,
                    background: c.sunken,
                    icon: form.isMerchant
                        ? Icons.storefront_rounded
                        : Icons.person_rounded,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PayeeField extends ConsumerStatefulWidget {
  const _PayeeField({
    required this.controller,
    required this.form,
    required this.onScan,
  });
  final TextEditingController controller;
  final PaymentFormController form;
  final VoidCallback onScan;

  @override
  ConsumerState<_PayeeField> createState() => _PayeeFieldState();
}

class _PayeeFieldState extends ConsumerState<_PayeeField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = widget.form;
    return RawAutocomplete<Payee>(
      textEditingController: widget.controller,
      focusNode: _focus,
      displayStringForOption: (p) => p.displayName,
      optionsBuilder: (value) async {
        if (value.text.trim().length < 2) return const [];
        return ref.read(paymentsRepoProvider).searchPayees(value.text);
      },
      onSelected: form.setPayee,
      fieldViewBuilder: (context, textController, focusNode, onSubmit) =>
          TextField(
            controller: textController,
            focusNode: focusNode,
            onChanged: form.setPayeeName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Paid to',
              hintText: 'Shop, person or UPI ID',
              prefixIcon: const Icon(Icons.storefront_outlined),
              helperText: form.payeeVpa,
              suffixIcon: IconButton(
                tooltip: 'Scan their QR (no payment)',
                icon: const Icon(Icons.qr_code_scanner_rounded),
                onPressed: widget.onScan,
              ),
            ),
          ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 6,
          color: context.colors.card,
          borderRadius: Radii.field,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240, maxWidth: 360),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final p in options)
                  ListTile(
                    dense: true,
                    title: Text(p.displayName),
                    subtitle: p.vpa == null ? null : Text(p.vpa!),
                    onTap: () => onSelected(p),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.controller,
    required this.focusNode,
    required this.form,
    required this.autofocus,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final PaymentFormController form;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = context.text.displayLarge?.copyWith(fontFeatures: tabular);
    return Column(
      children: [
        IntrinsicWidth(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            readOnly: form.amountLocked,
            onChanged: form.setAmountText,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              _AmountFormatter(),
            ],
            style: style,
            cursorColor: context.scheme.primary,
            decoration: InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              hintText: '0',
              hintStyle: style?.copyWith(color: c.inkFaint),
              prefixText: '₹',
              prefixStyle: style?.copyWith(
                fontSize: (style.fontSize ?? 48) * 0.6,
                color: c.inkMuted,
              ),
            ),
          ),
        ),
        const SizedBox(height: Space.xs),
        if (form.amountLocked)
          StatusPill(
            label: 'Amount set by the QR',
            color: c.inkMuted,
            background: c.sunken,
            icon: Icons.lock_outline_rounded,
          ),
      ],
    );
  }
}

/// Up to 9 rupee digits and 2 decimals.
class _AmountFormatter extends TextInputFormatter {
  static final _ok = RegExp(r'^\d{0,9}(\.\d{0,2})?$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var t = newValue.text;
    if (t.startsWith('.')) t = '0$t';
    if (!_ok.hasMatch(t)) return oldValue;
    // No leading zeros like "007".
    if (t.length > 1 && t.startsWith('0') && !t.startsWith('0.')) {
      t = t.replaceFirst(RegExp(r'^0+'), '');
      if (t.isEmpty || t.startsWith('.')) t = '0$t';
    }
    return TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: t.length),
    );
  }
}

class _TagsSection extends StatelessWidget {
  const _TagsSection({required this.form, required this.tags});
  final PaymentFormController form;
  final List<Tag> tags;

  @override
  Widget build(BuildContext context) {
    final selected = form.tagIds;
    // Selected tags first (in selection order), then the rest.
    final ordered = [
      for (final id in selected) ...tags.where((t) => t.id == id),
      ...tags.where((t) => !selected.contains(t.id)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tag', style: context.text.titleSmall),
        const SizedBox(height: Space.sm),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            for (final t in ordered)
              TagChip(
                tag: t,
                selected: selected.contains(t.id),
                suggested: t.id == form.suggestedTagId,
                onTap: () {
                  HapticFeedback.selectionClick();
                  form.toggleTag(t.id);
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// Amber at 80% of the tag's limit including this payment, red when over.
class _BudgetWarningLine extends ConsumerWidget {
  const _BudgetWarningLine({required this.form, required this.tags});
  final PaymentFormController form;
  final List<Tag> tags;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primaryId = form.tagIds.firstOrNull;
    final tag = tags.where((t) => t.id == primaryId).firstOrNull;
    if (tag == null || !tag.hasBudget) return const SizedBox(height: Space.xs);
    final period = BudgetPeriod.containing(
      form.paidAt,
      startDay: ref.watch(settingsProvider).value?.budgetStartDay ?? 1,
    );
    final ledger = ref.watch(ledgerProvider(period)).value;
    if (ledger == null) return const SizedBox(height: Space.xs);
    final original = form.original;
    final spentSoFar = ledger.counted
        .where(
          (e) =>
              e.payment.primaryTag?.id == tag.id &&
              e.payment.id != original?.id,
        )
        .fold<int>(0, (s, e) => s + e.netPaise);
    final w = warningFor(
      primaryTag: tag,
      spentSoFarPaise: spentSoFar,
      amountPaise: form.amountPaise ?? 0,
    );
    final c = context.colors;
    return AnimatedSwitcher(
      duration: Motion.medium,
      child: w == null
          ? Padding(
              key: const ValueKey('ok'),
              padding: const EdgeInsets.only(top: Space.sm),
              child: Text(
                '${formatRupees(tag.monthlyLimitPaise! - spentSoFar - (form.amountPaise ?? 0))} '
                'left in ${tag.name} after this',
                style: context.text.bodySmall?.copyWith(color: c.inkMuted),
              ),
            )
          : Container(
              key: ValueKey(w.level),
              margin: const EdgeInsets.only(top: Space.sm),
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.sm,
              ),
              decoration: BoxDecoration(
                color: w.level == BudgetLevel.over
                    ? c.dangerSoft
                    : c.warningSoft,
                borderRadius: Radii.field,
              ),
              child: Row(
                children: [
                  Icon(
                    w.level == BudgetLevel.over
                        ? Icons.error_outline_rounded
                        : Icons.warning_amber_rounded,
                    size: 18,
                    color: w.level == BudgetLevel.over ? c.danger : c.warning,
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Text(
                      w.level == BudgetLevel.over
                          ? 'This takes ${tag.name} ${formatRupees(-w.remainingAfterPaise)} over its '
                                '${formatRupees(w.limitPaise)} budget'
                          : '${tag.name} will be at ${(100 * w.spentAfterPaise / w.limitPaise).round()}% '
                                'of its budget · ${formatRupees(w.remainingAfterPaise)} left',
                      style: context.text.bodySmall?.copyWith(
                        color: w.level == BudgetLevel.over
                            ? c.danger
                            : c.warning,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _PlaceLine extends StatelessWidget {
  const _PlaceLine({required this.form, required this.onTap});
  final PaymentFormController form;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (icon, text, tappable) = switch (form.locationStatus) {
      LocationStatus.capturing => (
        Icons.my_location_rounded,
        'Finding where you are…',
        false,
      ),
      LocationStatus.captured => (
        Icons.place_rounded,
        form.placeLabel ?? 'Place saved · tap to name it',
        true,
      ),
      LocationStatus.unavailable => (
        Icons.location_off_outlined,
        'No location for this one',
        false,
      ),
      LocationStatus.none => (
        Icons.location_off_outlined,
        'No location',
        false,
      ),
    };
    return InkWell(
      onTap: tappable ? onTap : null,
      borderRadius: Radii.field,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: Space.sm,
          horizontal: Space.xs,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: form.locationStatus == LocationStatus.captured
                  ? context.scheme.primary
                  : c.inkFaint,
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Text(
                text,
                style: context.text.bodySmall?.copyWith(color: c.inkMuted),
              ),
            ),
            if (tappable)
              Icon(Icons.edit_outlined, size: 16, color: c.inkFaint),
          ],
        ),
      ),
    );
  }
}

class _RecordDetails extends StatelessWidget {
  const _RecordDetails({
    required this.form,
    required this.onPickDate,
    required this.onAddLocation,
    required this.onNamePlace,
  });

  final PaymentFormController form;
  final VoidCallback onPickDate;
  final VoidCallback onAddLocation;
  final VoidCallback onNamePlace;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.event_rounded),
            title: Text(formatDayTime(form.paidAt)),
            subtitle: const Text('When'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: onPickDate,
          ),
          const Divider(indent: Space.lg, endIndent: Space.lg),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.lg,
              vertical: Space.md,
            ),
            child: Row(
              children: [
                Icon(Icons.account_balance_wallet_outlined, color: c.inkMuted),
                const SizedBox(width: Space.lg),
                Expanded(
                  child: Text(
                    'Paid by',
                    style: context.text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (form.method == PaymentMethod.otherPaid)
                  Text('Someone else', style: context.text.bodyLarge)
                else
                  SegmentedButton<PaymentMethod>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: PaymentMethod.upi,
                        label: Text('UPI'),
                      ),
                      ButtonSegment(
                        value: PaymentMethod.cash,
                        label: Text('Cash'),
                      ),
                    ],
                    selected: {form.method},
                    onSelectionChanged: (s) => form.setMethod(s.first),
                  ),
              ],
            ),
          ),
          const Divider(indent: Space.lg, endIndent: Space.lg),
          switch (form.locationStatus) {
            LocationStatus.captured => ListTile(
              leading: Icon(Icons.place_rounded, color: context.scheme.primary),
              title: Text(form.placeLabel ?? 'Place saved'),
              subtitle: Text(
                form.placeLabel == null ? 'Tap to name it' : 'Where',
              ),
              onTap: onNamePlace,
              trailing: IconButton(
                tooltip: 'Remove place',
                icon: const Icon(Icons.close_rounded),
                onPressed: form.clearLocation,
              ),
            ),
            LocationStatus.capturing => const ListTile(
              leading: SizedBox(
                width: 24,
                height: 24,
                child: Padding(
                  padding: EdgeInsets.all(3),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              title: Text('Finding where you are…'),
            ),
            _ => ListTile(
              leading: const Icon(Icons.add_location_alt_outlined),
              title: const Text('Add current location'),
              subtitle: const Text('Optional'),
              onTap: onAddLocation,
            ),
          },
        ],
      ),
    );
  }
}

class _BottomBar extends ConsumerWidget {
  const _BottomBar({
    required this.mode,
    required this.form,
    required this.busy,
    required this.onPay,
    required this.onChooseApp,
    required this.onOpenApp,
    required this.onSave,
  });

  final PaymentFormMode mode;
  final PaymentFormController form;
  final bool busy;
  final VoidCallback onPay, onChooseApp, onOpenApp, onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final amount = form.amountPaise ?? 0;
    final enabled = form.canSubmit && !busy;
    final Widget body;
    if (mode == PaymentFormMode.pay) {
      final settings = ref.watch(settingsProvider).value;
      final apps = ref.watch(installedUpiAppsProvider).value ?? const [];
      final app = apps
          .where((a) => a.package == settings?.preferredUpiApp)
          .firstOrNull;
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onLongPress: enabled
                ? () {
                    HapticFeedback.heavyImpact();
                    onChooseApp();
                  }
                : null,
            child: FilledButton(
              onPressed: enabled ? onPay : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(58),
              ),
              child: busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (app != null) ...[
                          UpiAppIcon(app: app, size: 24),
                          const SizedBox(width: Space.sm),
                        ],
                        Text(
                          amount > 0
                              ? 'Pay ${formatRupees(amount)}${app != null ? ' with ${app.shortName}' : ''}'
                              : 'Enter an amount',
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: Space.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: enabled ? onOpenApp : null,
                child: Text(
                  'Pay inside ${app?.shortName ?? 'UPI app'} instead',
                ),
              ),
              Text('·', style: TextStyle(color: c.inkFaint)),
              TextButton(
                onPressed: enabled ? onChooseApp : null,
                child: const Text('Other app'),
              ),
            ],
          ),
        ],
      );
    } else {
      body = FilledButton(
        onPressed: enabled ? onSave : null,
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(58)),
        child: Text(
          mode == PaymentFormMode.edit ? 'Save changes' : 'Save payment',
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.paper,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            Space.page,
            Space.md,
            Space.page,
            Space.sm,
          ),
          child: body,
        ),
      ),
    );
  }
}
