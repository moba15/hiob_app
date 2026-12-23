// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'custom_multiselection_widget.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CustomMultiselectionWidget {

 WidgetType get type; set type(WidgetType value); String get id; set id(String value); String get name; set name(String value); String? get dataPoint; set dataPoint(String? value); String? get label; set label(String? value); Map<String, String> get selections; set selections(Map<String, String> value); DropdownMenuMode get dropdownMenuMode; set dropdownMenuMode(DropdownMenuMode value); CustomPopupmenu? get customPopupmenu; set customPopupmenu(CustomPopupmenu? value); WidgetTheme? get customTheme; set customTheme(WidgetTheme? value);
/// Create a copy of CustomMultiselectionWidget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomMultiselectionWidgetCopyWith<CustomMultiselectionWidget> get copyWith => _$CustomMultiselectionWidgetCopyWithImpl<CustomMultiselectionWidget>(this as CustomMultiselectionWidget, _$identity);

  /// Serializes this CustomMultiselectionWidget to a JSON map.
  Map<String, dynamic> toJson();




@override
String toString() {
  final _this = this as CustomMultiselectionWidget;
  return 'CustomMultiselectionWidget(isAbleToPopupMenu: ${_this.isAbleToPopupMenu}, hasCustomTheme: ${_this.hasCustomTheme}, type: ${_this.type}, id: ${_this.id}, name: ${_this.name}, dataPoint: ${_this.dataPoint}, label: ${_this.label}, selections: ${_this.selections}, dropdownMenuMode: ${_this.dropdownMenuMode}, customPopupmenu: ${_this.customPopupmenu}, customTheme: ${_this.customTheme})';
}


}

/// @nodoc
abstract mixin class $CustomMultiselectionWidgetCopyWith<$Res>  {
  factory $CustomMultiselectionWidgetCopyWith(CustomMultiselectionWidget value, $Res Function(CustomMultiselectionWidget) _then) = _$CustomMultiselectionWidgetCopyWithImpl;
@useResult
$Res call({
 WidgetType type, String id, String name, String? dataPoint, String? label, Map<String, String> selections, DropdownMenuMode dropdownMenuMode, CustomPopupmenu? customPopupmenu, WidgetTheme? customTheme
});


$CustomPopupmenuCopyWith<$Res>? get customPopupmenu;$WidgetThemeCopyWith<$Res>? get customTheme;

}
/// @nodoc
class _$CustomMultiselectionWidgetCopyWithImpl<$Res>
    implements $CustomMultiselectionWidgetCopyWith<$Res> {
  _$CustomMultiselectionWidgetCopyWithImpl(this._self, this._then);

  final CustomMultiselectionWidget _self;
  final $Res Function(CustomMultiselectionWidget) _then;

/// Create a copy of CustomMultiselectionWidget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? id = null,Object? name = null,Object? dataPoint = freezed,Object? label = freezed,Object? selections = null,Object? dropdownMenuMode = null,Object? customPopupmenu = freezed,Object? customTheme = freezed,}) {
  return _then(CustomMultiselectionWidget(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as WidgetType,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dataPoint: freezed == dataPoint ? _self.dataPoint : dataPoint // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,selections: null == selections ? _self.selections : selections // ignore: cast_nullable_to_non_nullable
as Map<String, String>,dropdownMenuMode: null == dropdownMenuMode ? _self.dropdownMenuMode : dropdownMenuMode // ignore: cast_nullable_to_non_nullable
as DropdownMenuMode,customPopupmenu: freezed == customPopupmenu ? _self.customPopupmenu : customPopupmenu // ignore: cast_nullable_to_non_nullable
as CustomPopupmenu?,customTheme: freezed == customTheme ? _self.customTheme : customTheme // ignore: cast_nullable_to_non_nullable
as WidgetTheme?,
  ));
}
/// Create a copy of CustomMultiselectionWidget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomPopupmenuCopyWith<$Res>? get customPopupmenu {
    if (_self.customPopupmenu == null) {
    return null;
  }

  return $CustomPopupmenuCopyWith<$Res>(_self.customPopupmenu!, (value) {
    return _then(_self.copyWith(customPopupmenu: value));
  });
}/// Create a copy of CustomMultiselectionWidget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WidgetThemeCopyWith<$Res>? get customTheme {
    if (_self.customTheme == null) {
    return null;
  }

  return $WidgetThemeCopyWith<$Res>(_self.customTheme!, (value) {
    return _then(_self.copyWith(customTheme: value));
  });
}
}


/// Adds pattern-matching-related methods to [CustomMultiselectionWidget].
extension CustomMultiselectionWidgetPatterns on CustomMultiselectionWidget {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomMultiselectionWidget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomMultiselectionWidget() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomMultiselectionWidget value)  $default,){
final _that = this;
switch (_that) {
case _CustomMultiselectionWidget():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomMultiselectionWidget value)?  $default,){
final _that = this;
switch (_that) {
case _CustomMultiselectionWidget() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WidgetType type,  String id,  String name,  String? dataPoint,  String? label,  Map<String, String> selections,  DropdownMenuMode dropdownMenuMode,  CustomPopupmenu? customPopupmenu,  WidgetTheme? customTheme)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomMultiselectionWidget() when $default != null:
return $default(_that.type,_that.id,_that.name,_that.dataPoint,_that.label,_that.selections,_that.dropdownMenuMode,_that.customPopupmenu,_that.customTheme);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WidgetType type,  String id,  String name,  String? dataPoint,  String? label,  Map<String, String> selections,  DropdownMenuMode dropdownMenuMode,  CustomPopupmenu? customPopupmenu,  WidgetTheme? customTheme)  $default,) {final _that = this;
switch (_that) {
case _CustomMultiselectionWidget():
return $default(_that.type,_that.id,_that.name,_that.dataPoint,_that.label,_that.selections,_that.dropdownMenuMode,_that.customPopupmenu,_that.customTheme);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WidgetType type,  String id,  String name,  String? dataPoint,  String? label,  Map<String, String> selections,  DropdownMenuMode dropdownMenuMode,  CustomPopupmenu? customPopupmenu,  WidgetTheme? customTheme)?  $default,) {final _that = this;
switch (_that) {
case _CustomMultiselectionWidget() when $default != null:
return $default(_that.type,_that.id,_that.name,_that.dataPoint,_that.label,_that.selections,_that.dropdownMenuMode,_that.customPopupmenu,_that.customTheme);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomMultiselectionWidget extends CustomMultiselectionWidget implements CustomWidget {
   _CustomMultiselectionWidget({this.type = WidgetType.multiselection, required this.id, required this.name, required this.dataPoint, this.label, required this.selections, this.dropdownMenuMode = DropdownMenuMode.dropdown, this.customPopupmenu, this.customTheme}): super._();
  factory _CustomMultiselectionWidget.fromJson(Map<String, dynamic> json) => _$CustomMultiselectionWidgetFromJson(json);

@override@JsonKey()  WidgetType type;
@override  String id;
@override  String name;
@override  String? dataPoint;
@override  String? label;
@override  Map<String, String> selections;
@override@JsonKey()  DropdownMenuMode dropdownMenuMode;
@override  CustomPopupmenu? customPopupmenu;
@override  WidgetTheme? customTheme;

/// Create a copy of CustomMultiselectionWidget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomMultiselectionWidgetCopyWith<_CustomMultiselectionWidget> get copyWith => __$CustomMultiselectionWidgetCopyWithImpl<_CustomMultiselectionWidget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomMultiselectionWidgetToJson(this, );
}



@override
String toString() {
    return 'CustomMultiselectionWidget(type: $type, id: $id, name: $name, dataPoint: $dataPoint, label: $label, selections: $selections, dropdownMenuMode: $dropdownMenuMode, customPopupmenu: $customPopupmenu, customTheme: $customTheme)';
}


}

/// @nodoc
abstract mixin class _$CustomMultiselectionWidgetCopyWith<$Res> implements $CustomMultiselectionWidgetCopyWith<$Res> {
  factory _$CustomMultiselectionWidgetCopyWith(_CustomMultiselectionWidget value, $Res Function(_CustomMultiselectionWidget) _then) = __$CustomMultiselectionWidgetCopyWithImpl;
@override @useResult
$Res call({
 WidgetType type, String id, String name, String? dataPoint, String? label, Map<String, String> selections, DropdownMenuMode dropdownMenuMode, CustomPopupmenu? customPopupmenu, WidgetTheme? customTheme
});


@override $CustomPopupmenuCopyWith<$Res>? get customPopupmenu;@override $WidgetThemeCopyWith<$Res>? get customTheme;

}
/// @nodoc
class __$CustomMultiselectionWidgetCopyWithImpl<$Res>
    implements _$CustomMultiselectionWidgetCopyWith<$Res> {
  __$CustomMultiselectionWidgetCopyWithImpl(this._self, this._then);

  final _CustomMultiselectionWidget _self;
  final $Res Function(_CustomMultiselectionWidget) _then;

/// Create a copy of CustomMultiselectionWidget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? id = null,Object? name = null,Object? dataPoint = freezed,Object? label = freezed,Object? selections = null,Object? dropdownMenuMode = null,Object? customPopupmenu = freezed,Object? customTheme = freezed,}) {
  return _then(_CustomMultiselectionWidget(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as WidgetType,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dataPoint: freezed == dataPoint ? _self.dataPoint : dataPoint // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,selections: null == selections ? _self.selections : selections // ignore: cast_nullable_to_non_nullable
as Map<String, String>,dropdownMenuMode: null == dropdownMenuMode ? _self.dropdownMenuMode : dropdownMenuMode // ignore: cast_nullable_to_non_nullable
as DropdownMenuMode,customPopupmenu: freezed == customPopupmenu ? _self.customPopupmenu : customPopupmenu // ignore: cast_nullable_to_non_nullable
as CustomPopupmenu?,customTheme: freezed == customTheme ? _self.customTheme : customTheme // ignore: cast_nullable_to_non_nullable
as WidgetTheme?,
  ));
}

/// Create a copy of CustomMultiselectionWidget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomPopupmenuCopyWith<$Res>? get customPopupmenu {
    if (_self.customPopupmenu == null) {
    return null;
  }

  return $CustomPopupmenuCopyWith<$Res>(_self.customPopupmenu!, (value) {
    return _then(_self.copyWith(customPopupmenu: value));
  });
}/// Create a copy of CustomMultiselectionWidget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WidgetThemeCopyWith<$Res>? get customTheme {
    if (_self.customTheme == null) {
    return null;
  }

  return $WidgetThemeCopyWith<$Res>(_self.customTheme!, (value) {
    return _then(_self.copyWith(customTheme: value));
  });
}
}

// dart format on
