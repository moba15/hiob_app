// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'custom_popupmenu.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PopupmenuEntry {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PopupmenuEntry);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PopupmenuEntry()';
}


}

/// @nodoc
class $PopupmenuEntryCopyWith<$Res>  {
$PopupmenuEntryCopyWith(PopupmenuEntry _, $Res Function(PopupmenuEntry) __);
}


/// Adds pattern-matching-related methods to [PopupmenuEntry].
extension PopupmenuEntryPatterns on PopupmenuEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _WidgetPopupmenuEntry value)?  widget,TResult Function( _ReferencePopupmenuEntry value)?  reference,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WidgetPopupmenuEntry() when widget != null:
return widget(_that);case _ReferencePopupmenuEntry() when reference != null:
return reference(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _WidgetPopupmenuEntry value)  widget,required TResult Function( _ReferencePopupmenuEntry value)  reference,}){
final _that = this;
switch (_that) {
case _WidgetPopupmenuEntry():
return widget(_that);case _ReferencePopupmenuEntry():
return reference(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _WidgetPopupmenuEntry value)?  widget,TResult? Function( _ReferencePopupmenuEntry value)?  reference,}){
final _that = this;
switch (_that) {
case _WidgetPopupmenuEntry() when widget != null:
return widget(_that);case _ReferencePopupmenuEntry() when reference != null:
return reference(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( CustomWidget customWidget)?  widget,TResult Function( String reference)?  reference,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WidgetPopupmenuEntry() when widget != null:
return widget(_that.customWidget);case _ReferencePopupmenuEntry() when reference != null:
return reference(_that.reference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( CustomWidget customWidget)  widget,required TResult Function( String reference)  reference,}) {final _that = this;
switch (_that) {
case _WidgetPopupmenuEntry():
return widget(_that.customWidget);case _ReferencePopupmenuEntry():
return reference(_that.reference);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( CustomWidget customWidget)?  widget,TResult? Function( String reference)?  reference,}) {final _that = this;
switch (_that) {
case _WidgetPopupmenuEntry() when widget != null:
return widget(_that.customWidget);case _ReferencePopupmenuEntry() when reference != null:
return reference(_that.reference);case _:
  return null;

}
}

}

/// @nodoc


class _WidgetPopupmenuEntry implements PopupmenuEntry {
  const _WidgetPopupmenuEntry(this.customWidget);
  

 final  CustomWidget customWidget;

/// Create a copy of PopupmenuEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WidgetPopupmenuEntryCopyWith<_WidgetPopupmenuEntry> get copyWith => __$WidgetPopupmenuEntryCopyWithImpl<_WidgetPopupmenuEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WidgetPopupmenuEntry&&(identical(other.customWidget, customWidget) || other.customWidget == customWidget));
}


@override
int get hashCode {
    return Object.hash(runtimeType,customWidget);
}

@override
String toString() {
    return 'PopupmenuEntry.widget(customWidget: $customWidget)';
}


}

/// @nodoc
abstract mixin class _$WidgetPopupmenuEntryCopyWith<$Res> implements $PopupmenuEntryCopyWith<$Res> {
  factory _$WidgetPopupmenuEntryCopyWith(_WidgetPopupmenuEntry value, $Res Function(_WidgetPopupmenuEntry) _then) = __$WidgetPopupmenuEntryCopyWithImpl;
@useResult
$Res call({
 CustomWidget customWidget
});




}
/// @nodoc
class __$WidgetPopupmenuEntryCopyWithImpl<$Res>
    implements _$WidgetPopupmenuEntryCopyWith<$Res> {
  __$WidgetPopupmenuEntryCopyWithImpl(this._self, this._then);

  final _WidgetPopupmenuEntry _self;
  final $Res Function(_WidgetPopupmenuEntry) _then;

/// Create a copy of PopupmenuEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? customWidget = null,}) {
  return _then(_WidgetPopupmenuEntry(
null == customWidget ? _self.customWidget : customWidget // ignore: cast_nullable_to_non_nullable
as CustomWidget,
  ));
}


}

/// @nodoc


class _ReferencePopupmenuEntry implements PopupmenuEntry {
  const _ReferencePopupmenuEntry(this.reference);
  

 final  String reference;

/// Create a copy of PopupmenuEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReferencePopupmenuEntryCopyWith<_ReferencePopupmenuEntry> get copyWith => __$ReferencePopupmenuEntryCopyWithImpl<_ReferencePopupmenuEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReferencePopupmenuEntry&&(identical(other.reference, reference) || other.reference == reference));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reference);
}

@override
String toString() {
    return 'PopupmenuEntry.reference(reference: $reference)';
}


}

/// @nodoc
abstract mixin class _$ReferencePopupmenuEntryCopyWith<$Res> implements $PopupmenuEntryCopyWith<$Res> {
  factory _$ReferencePopupmenuEntryCopyWith(_ReferencePopupmenuEntry value, $Res Function(_ReferencePopupmenuEntry) _then) = __$ReferencePopupmenuEntryCopyWithImpl;
@useResult
$Res call({
 String reference
});




}
/// @nodoc
class __$ReferencePopupmenuEntryCopyWithImpl<$Res>
    implements _$ReferencePopupmenuEntryCopyWith<$Res> {
  __$ReferencePopupmenuEntryCopyWithImpl(this._self, this._then);

  final _ReferencePopupmenuEntry _self;
  final $Res Function(_ReferencePopupmenuEntry) _then;

/// Create a copy of PopupmenuEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reference = null,}) {
  return _then(_ReferencePopupmenuEntry(
null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CustomPopupmenu {

@PopupmenuEntryConverter() List<PopupmenuEntry> get entries;@PopupmenuEntryConverter() set entries(List<PopupmenuEntry> value);
/// Create a copy of CustomPopupmenu
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomPopupmenuCopyWith<CustomPopupmenu> get copyWith => _$CustomPopupmenuCopyWithImpl<CustomPopupmenu>(this as CustomPopupmenu, _$identity);

  /// Serializes this CustomPopupmenu to a JSON map.
  Map<String, dynamic> toJson();




@override
String toString() {
  final _this = this as CustomPopupmenu;
  return 'CustomPopupmenu(entries: ${_this.entries})';
}


}

/// @nodoc
abstract mixin class $CustomPopupmenuCopyWith<$Res>  {
  factory $CustomPopupmenuCopyWith(CustomPopupmenu value, $Res Function(CustomPopupmenu) _then) = _$CustomPopupmenuCopyWithImpl;
@useResult
$Res call({
@PopupmenuEntryConverter() List<PopupmenuEntry> entries
});




}
/// @nodoc
class _$CustomPopupmenuCopyWithImpl<$Res>
    implements $CustomPopupmenuCopyWith<$Res> {
  _$CustomPopupmenuCopyWithImpl(this._self, this._then);

  final CustomPopupmenu _self;
  final $Res Function(CustomPopupmenu) _then;

/// Create a copy of CustomPopupmenu
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,}) {
  return _then(CustomPopupmenu(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<PopupmenuEntry>,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomPopupmenu].
extension CustomPopupmenuPatterns on CustomPopupmenu {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomPopupmenu value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomPopupmenu() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomPopupmenu value)  $default,){
final _that = this;
switch (_that) {
case _CustomPopupmenu():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomPopupmenu value)?  $default,){
final _that = this;
switch (_that) {
case _CustomPopupmenu() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@PopupmenuEntryConverter()  List<PopupmenuEntry> entries)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomPopupmenu() when $default != null:
return $default(_that.entries);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@PopupmenuEntryConverter()  List<PopupmenuEntry> entries)  $default,) {final _that = this;
switch (_that) {
case _CustomPopupmenu():
return $default(_that.entries);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@PopupmenuEntryConverter()  List<PopupmenuEntry> entries)?  $default,) {final _that = this;
switch (_that) {
case _CustomPopupmenu() when $default != null:
return $default(_that.entries);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomPopupmenu extends CustomPopupmenu {
   _CustomPopupmenu({@PopupmenuEntryConverter() required this.entries}): super._();
  factory _CustomPopupmenu.fromJson(Map<String, dynamic> json) => _$CustomPopupmenuFromJson(json);

@override@PopupmenuEntryConverter()  List<PopupmenuEntry> entries;

/// Create a copy of CustomPopupmenu
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomPopupmenuCopyWith<_CustomPopupmenu> get copyWith => __$CustomPopupmenuCopyWithImpl<_CustomPopupmenu>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomPopupmenuToJson(this, );
}



@override
String toString() {
    return 'CustomPopupmenu(entries: $entries)';
}


}

/// @nodoc
abstract mixin class _$CustomPopupmenuCopyWith<$Res> implements $CustomPopupmenuCopyWith<$Res> {
  factory _$CustomPopupmenuCopyWith(_CustomPopupmenu value, $Res Function(_CustomPopupmenu) _then) = __$CustomPopupmenuCopyWithImpl;
@override @useResult
$Res call({
@PopupmenuEntryConverter() List<PopupmenuEntry> entries
});




}
/// @nodoc
class __$CustomPopupmenuCopyWithImpl<$Res>
    implements _$CustomPopupmenuCopyWith<$Res> {
  __$CustomPopupmenuCopyWithImpl(this._self, this._then);

  final _CustomPopupmenu _self;
  final $Res Function(_CustomPopupmenu) _then;

/// Create a copy of CustomPopupmenu
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,}) {
  return _then(_CustomPopupmenu(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<PopupmenuEntry>,
  ));
}


}

// dart format on
