import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/limits.dart';
import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/owner.dart';
import '../../models/property.dart';
import '../../models/property_details.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/property_form_provider.dart';
import '../../providers/property_photos_provider.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/form_page.dart';
import '../../widgets/location_fields.dart';
import '../../widgets/number_field.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/state_view.dart';
import 'owner_picker.dart';
import 'photos_step.dart';

/// SCR-08. Adds a property, or edits a saved one.
class PropertyFormScreen extends StatelessWidget {
  const PropertyFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final form = context.watch<PropertyFormProvider>();
    if (form.state case ViewData(:final value)) {
      return _PropertyForm(data: value);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('İlan')),
      body: StateView(
        state: form.state,
        onRetry: form.reload,
        emptyMessage: '',
        builder: (_, _) => const SizedBox.shrink(),
      ),
    );
  }
}

class _PropertyForm extends StatefulWidget {
  const _PropertyForm({required this.data});

  final PropertyFormData data;

  @override
  State<_PropertyForm> createState() => _PropertyFormState();
}

class _PropertyFormState extends State<_PropertyForm> with FormSubmitter {
  static const _stepNames = ['Temel bilgiler', 'Ayrıntılar', 'Fotoğraflar'];

  late final _saved = widget.data.property;
  late final _content = _saved?.content;
  late final _details = widget.data.details;

  late final _title = TextEditingController(text: _content?.title);
  late final _price = TextEditingController(text: _number(_content?.price));
  late final _area = TextEditingController(text: _number(_content?.areaM2));
  late final _description = TextEditingController(text: _content?.description);
  late final _address = TextEditingController(text: _details?.address);
  late final _note = TextEditingController(text: _details?.internalNote);

  late TransactionType _transactionType =
      _content?.transactionType ?? TransactionType.forSale;
  late PropertyType _propertyType =
      _content?.propertyType ?? PropertyType.apartment;
  late String? _roomLayout = _content?.roomLayout;
  late String? _cityId = _content?.cityId;
  late String? _districtId = _content?.districtId;
  late final Set<String> _featureIds = {...?_content?.featureIds};
  late Owner? _owner = switch ((_saved, _details)) {
    (final saved?, final details?) => Owner(
      id: saved.content.ownerId,
      officeId: saved.officeId,
      createdBy: '',
      fullName: details.ownerName,
      phone: details.ownerPhone,
    ),
    _ => null,
  };

  int _step = 0;

  /// Something on the screen is not saved.
  bool _isDirty = false;

  PropertyPhotosProvider? _photos;

  bool get _isDraft => _saved == null || _saved.status == PropertyStatus.draft;

  List<TextEditingController> get _controllers => [
    _title,
    _price,
    _area,
    _description,
    _address,
    _note,
  ];

  static String? _number(int? value) =>
      value == null ? null : Formatters.grouped(value);

  @override
  void initState() {
    super.initState();
    for (final controller in _controllers) {
      controller.addListener(() => _isDirty = true);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    _photos?.dispose();
    super.dispose();
  }

  void _change(VoidCallback change) => setState(() {
    change();
    _isDirty = true;
  });

  Future<void> _save() async {
    final form = context.read<PropertyFormProvider>();
    final city = widget.data.cities.firstWhere((city) => city.id == _cityId);
    final district = city.districts.firstWhere(
      (district) => district.id == _districtId,
    );
    final note = _note.text.trim();
    final isSaved = await submit(
      () => form.save(
        PropertyContent(
          ownerId: _owner!.id,
          transactionType: _transactionType,
          propertyType: _propertyType,
          title: _title.text.trim(),
          description: _description.text.trim(),
          price: Formatters.numberOf(_price.text)!,
          cityId: city.id,
          cityName: city.name,
          districtId: district.id,
          districtName: district.name,
          areaM2: Formatters.numberOf(_area.text)!,
          roomLayout: _propertyType.hasRooms ? _roomLayout : null,
          featureIds: [
            for (final feature in widget.data.features)
              if (_featureIds.contains(feature.id)) feature.id,
          ],
        ),
        PropertyDetails(
          address: _address.text.trim(),
          ownerName: _owner!.fullName,
          ownerPhone: _owner!.phone,
          internalNote: note.isEmpty ? null : note,
        ),
      ),
    );
    if (!isSaved || !mounted) return;
    _photos ??= PropertyPhotosProvider(
      photos: context.read(),
      images: context.read(),
      connectivity: context.read(),
      changes: context.read(),
      propertyId: form.savedId!,
      mayBeEmpty: _isDraft,
    );
    setState(() {
      _isDirty = false;
      _step = 2;
    });
  }

  Future<void> _next() async {
    if (await submit(() async {}) && mounted) setState(() => _step = 1);
  }

  Future<void> _back() async {
    final isUploading = _photos?.uploads.isNotEmpty ?? false;
    if (_step == 1 || (_step == 2 && !isUploading)) {
      setState(() => _step--);
      return;
    }
    if (_step == 2 || _isDirty) {
      final leaves = await ConfirmDialog.show(
        context,
        title: 'Formdan çık',
        message: _step == 2
            ? 'Yüklenmeyen fotoğraflar kaybolacak.'
            : 'Girdiğiniz bilgiler kaydedilmedi. Çıkarsanız silinecek.',
        confirmLabel: 'Çık',
        isDestructive: true,
      );
      if (!leaves || !mounted) return;
    }
    context.canPop() ? context.pop() : context.go(AppRoutes.portfolio);
  }

  /// Shows the property. The form is not below it any more.
  void _finish() {
    final id = context.read<PropertyFormProvider>().savedId!;
    _saved != null && context.canPop()
        ? context.pop()
        : context.pushReplacement(AppRoutes.propertyPath(id));
  }

  Future<void> _publish() async {
    final form = context.read<PropertyFormProvider>();
    final messenger = ScaffoldMessenger.of(context);
    if (await submit(form.publish) && mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('İlan yayına alındı.')),
      );
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final isBusy = context.watch<PropertyFormProvider>().isBusy;

    return FormPage(
      // Each step starts at its top.
      key: ValueKey(_step),
      title: _saved == null ? 'İlan ekle' : 'İlanı düzenle',
      formKey: formKey,
      error: error,
      onBack: isBusy ? () {} : _back,
      banner: isOnline ? null : const OfflineBanner(),
      action: switch (_step) {
        0 => BusyButton(label: 'Devam et', isBusy: false, onPressed: _next),
        1 => BusyButton(
          label: _isDraft ? 'Taslağı kaydet' : 'Kaydet',
          isBusy: isBusy,
          onPressed: isOnline ? _save : null,
        ),
        _ => ListenableBuilder(
          listenable: _photos!,
          builder: (context, _) => _LastButtons(
            photos: _photos!,
            isDraft: _isDraft,
            isBusy: isBusy,
            onLeave: _finish,
            onPublish: isOnline ? _publish : null,
          ),
        ),
      },
      children: [
        Text(
          'Adım ${_step + 1}/3 · ${_stepNames[_step]}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        ...switch (_step) {
          0 => _basics(),
          1 => _more(),
          _ => [
            ChangeNotifierProvider.value(
              value: _photos!,
              child: const PhotosStep(),
            ),
          ],
        },
      ],
    );
  }

  static const _gap = SizedBox(height: AppSpacing.lg);

  List<Widget> _basics() => [
    SegmentedButton<TransactionType>(
      showSelectedIcon: false,
      segments: [
        for (final type in TransactionType.values)
          ButtonSegment(value: type, label: Text(type.label)),
      ],
      selected: {_transactionType},
      onSelectionChanged: (types) =>
          _change(() => _transactionType = types.single),
    ),
    _gap,
    DropdownButtonFormField<PropertyType>(
      initialValue: _propertyType,
      isExpanded: true,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: const InputDecoration(
        labelText: 'Mülk türü',
        prefixIcon: Icon(Icons.home_work_outlined),
      ),
      items: [
        for (final type in PropertyType.values)
          DropdownMenuItem(value: type, child: Text(type.label)),
      ],
      onChanged: (type) => _change(() => _propertyType = type!),
    ),
    _gap,
    TextFormField(
      controller: _title,
      validator: Validators.title,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.next,
      maxLength: Limits.titleMax,
      decoration: const InputDecoration(
        labelText: 'Başlık',
        prefixIcon: Icon(Icons.title),
        errorMaxLines: 3,
      ),
    ),
    const SizedBox(height: AppSpacing.sm),
    NumberField.money(
      controller: _price,
      label: _transactionType == TransactionType.forRent
          ? 'Aylık kira'
          : 'Fiyat',
    ),
    _gap,
    LocationFields(
      cities: widget.data.cities,
      cityId: _cityId,
      districtId: _districtId,
      onChanged: (cityId, districtId) => _change(() {
        _cityId = cityId;
        _districtId = districtId;
      }),
    ),
    _gap,
    OwnerField(
      owner: _owner,
      // After publishing, offers belong to this owner.
      onChanged: _isDraft ? (owner) => _change(() => _owner = owner) : null,
    ),
  ];

  List<Widget> _more() => [
    NumberField.area(controller: _area),
    if (_propertyType.hasRooms) ...[
      _gap,
      DropdownButtonFormField<String>(
        initialValue: _roomLayout,
        isExpanded: true,
        style: Theme.of(context).textTheme.bodyLarge,
        menuMaxHeight: 400,
        decoration: const InputDecoration(
          labelText: 'Oda sayısı',
          prefixIcon: Icon(Icons.bed_outlined),
        ),
        items: [
          for (final layout in RoomLayouts.all)
            DropdownMenuItem(
              value: layout,
              child: Text(RoomLayouts.label(layout)),
            ),
        ],
        validator: (layout) => layout == null ? 'Oda sayısı seçin.' : null,
        onChanged: (layout) => _change(() => _roomLayout = layout),
      ),
    ],
    _gap,
    TextFormField(
      controller: _description,
      validator: Validators.description,
      textCapitalization: TextCapitalization.sentences,
      minLines: 4,
      maxLines: 10,
      maxLength: Limits.descriptionMax,
      decoration: const InputDecoration(
        labelText: 'Açıklama',
        alignLabelWithHint: true,
        errorMaxLines: 3,
      ),
    ),
    for (final category in {
      for (final feature in widget.data.features) feature.category,
    }) ...[
      const SizedBox(height: AppSpacing.sm),
      Text(category.label, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        children: [
          for (final feature in widget.data.features)
            if (feature.category == category)
              FilterChip(
                label: Text(feature.name),
                selected: _featureIds.contains(feature.id),
                onSelected: (isSelected) => _change(
                  () => isSelected
                      ? _featureIds.add(feature.id)
                      : _featureIds.remove(feature.id),
                ),
              ),
        ],
      ),
    ],
    _gap,
    Text(
      'Aşağıdaki bilgileri yalnızca siz ve ofis yöneticisi görür.',
      style: Theme.of(context).textTheme.bodySmall,
    ),
    const SizedBox(height: AppSpacing.md),
    TextFormField(
      controller: _address,
      validator: Validators.officeAddress,
      textCapitalization: TextCapitalization.sentences,
      keyboardType: TextInputType.streetAddress,
      minLines: 2,
      maxLines: 4,
      decoration: const InputDecoration(
        labelText: 'Açık adres',
        prefixIcon: Icon(Icons.place_outlined),
        errorMaxLines: 3,
      ),
    ),
    _gap,
    TextFormField(
      controller: _note,
      validator: Validators.optionalNote,
      textCapitalization: TextCapitalization.sentences,
      minLines: 2,
      maxLines: 5,
      decoration: const InputDecoration(
        labelText: 'Ofis içi not (isteğe bağlı)',
        prefixIcon: Icon(Icons.sticky_note_2_outlined),
        errorMaxLines: 3,
      ),
    ),
  ];
}

class _LastButtons extends StatelessWidget {
  const _LastButtons({
    required this.photos,
    required this.isDraft,
    required this.isBusy,
    required this.onLeave,
    required this.onPublish,
  });

  final PropertyPhotosProvider photos;
  final bool isDraft;
  final bool isBusy;
  final VoidCallback onLeave;
  final VoidCallback? onPublish;

  @override
  Widget build(BuildContext context) {
    final isWaiting = photos.isUploading || isBusy;
    if (!isDraft) {
      return FilledButton(
        onPressed: isWaiting ? null : onLeave,
        child: const Text('Bitti'),
      );
    }
    final hasPhoto = photos.photos.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // BR-05
        if (!hasPhoto) ...[
          const Text(
            'Yayına almak için en az bir fotoğraf ekleyin.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        BusyButton(
          label: 'Yayına al',
          isBusy: isBusy,
          onPressed: hasPhoto && !photos.isUploading ? onPublish : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton(
          onPressed: isWaiting ? null : onLeave,
          child: const Text('Taslak bırak'),
        ),
      ],
    );
  }
}
