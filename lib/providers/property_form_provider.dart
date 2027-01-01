import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/app_user.dart';
import '../models/city.dart';
import '../models/property.dart';
import '../models/property_details.dart';
import '../models/property_feature.dart';
import '../repositories/feature_repository.dart';
import '../repositories/location_repository.dart';
import '../repositories/property_repository.dart';
import '../services/connectivity_service.dart';
import 'match_notifier.dart';
import 'record_changes.dart';
import 'single_operation.dart';

/// What the form needs before it opens.
@immutable
class PropertyFormData {
  const PropertyFormData({
    required this.cities,
    required this.features,
    this.property,
    this.details,
  });

  final List<City> cities;
  final List<PropertyFeature> features;

  /// Null for a new property.
  final Property? property;
  final PropertyDetails? details;
}

/// Saves the steps of the property form (SCR-08).
class PropertyFormProvider extends ChangeNotifier with SingleOperation {
  PropertyFormProvider({
    required this._properties,
    required this._features,
    required this._locations,
    required this._matches,
    required this._connectivity,
    required this._changes,
    required this._user,
    this._savedId,
  }) {
    unawaited(reload());
  }

  final PropertyRepository _properties;
  final FeatureRepository _features;
  final LocationRepository _locations;
  final MatchNotifier _matches;
  final ConnectivityService _connectivity;
  final RecordChanges _changes;
  final AppUser _user;

  /// Null until the draft is saved.
  String? _savedId;
  String? get savedId => _savedId;

  /// The same for every try, so that the draft is saved once (AR-21).
  late String _newId = _properties.newId();

  ViewState<PropertyFormData> _state = const ViewLoading();
  ViewState<PropertyFormData> get state => _state;

  Future<void> reload() async {
    _state = const ViewLoading();
    notify();
    try {
      final id = _savedId;
      final cities = await _locations.cities();
      final features = await _features.all();
      final property = id == null ? null : await _properties.read(id);
      if (property != null && !property.status.isOpen) {
        throw AppException.rule('Kapanmış ilan düzenlenemez.');
      }
      _state = ViewData(
        PropertyFormData(
          cities: cities,
          features: features,
          property: property,
          details: id == null ? null : await _properties.readDetails(id),
        ),
      );
    } on AppException catch (error) {
      _state = ViewError(error);
    }
    notify();
  }

  Future<void> save(PropertyContent content, PropertyDetails details) =>
      runOnce(() async {
        await _connectivity.ensureOnline();
        final id = _savedId;
        if (id == null) {
          try {
            await _properties.create(
              id: _newId,
              agent: _user,
              content: content,
              details: details,
            );
          } on AppException catch (error) {
            // Another property may have this number. After a lost connection
            // the draft may be saved already, so the number stays.
            if (error.kind != AppErrorKind.network) {
              _newId = _properties.newId();
            }
            rethrow;
          }
          _savedId = _newId;
        } else {
          await _properties.update(
            await _properties.read(id),
            actor: _user,
            content: content,
            details: details,
          );
        }
        _changes.report(RecordKind.property);
      });

  Future<void> publish() => runOnce(() async {
    await _connectivity.ensureOnline();
    final property = await _properties.read(_savedId!);
    await _properties.changeStatus(
      property,
      PropertyStatus.published,
      actor: _user,
    );
    unawaited(_matches.tell(property, _user));
    _changes.report(RecordKind.property);
  });
}
