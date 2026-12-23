import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home/device/object/iobroker_object.dart';
import 'package:smart_home/model/device/device_interface.dart';

/// Backend-agnostic custom device (e.g., Home Assistant entity) that does NOT
/// extend IobrokerObject.
class _CustomBackendEntity extends DeviceInterface {
  final String domain;

  _CustomBackendEntity({
    required super.id,
    required this.domain,
    super.name,
    super.desc,
    super.stateType,
    super.read,
    super.write,
    super.role,
    super.min,
    super.max,
    super.step,
  });
}

void main() {
  group('DeviceInterface Backend-Agnostic Metadata (Blackbox - PLAN Phase 1.4)', () {
    // What: Verifies all 9 promoted metadata fields (name, desc, stateType,
    //       min, max, step, read, write, role) are accessible directly on a
    //       non-ioBroker DeviceInterface reference.
    // Why:  PLAN Phase 1.4 promotes these fields from IobrokerObject to
    //       DeviceInterface so StateSearchBar and widgets remain backend-agnostic
    //       for future Home Assistant integration.
    test(
      'DEV-01: common metadata fields are accessible on DeviceInterface without IobrokerObject cast',
      () {
        final DeviceInterface genericDevice = _CustomBackendEntity(
          id: 'climate.living_room#temperature',
          domain: 'climate',
          name: 'Living Room Target Temp',
          desc: 'Target temperature setpoint',
          stateType: 'number',
          read: true,
          write: true,
          role: 'level.temperature',
          min: 15,
          max: 30,
          step: 1,
        );

        expect(genericDevice, isNot(isA<IobrokerObject>()));
        expect(genericDevice.id, 'climate.living_room#temperature');
        expect(genericDevice.name, 'Living Room Target Temp');
        expect(genericDevice.desc, 'Target temperature setpoint');
        expect(genericDevice.stateType, 'number');
        expect(genericDevice.read, isTrue);
        expect(genericDevice.write, isTrue);
        expect(genericDevice.role, 'level.temperature');
        expect(genericDevice.min, 15);
        expect(genericDevice.max, 30);
        expect(genericDevice.step, 1);
      },
    );

    // What: Verifies DeviceInterface can be constructed with only an id,
    //       defaulting all optional metadata fields to null.
    // Why:  Backends or minimal sensors often omit optional attributes such as
    //       min, max, step, or desc; DeviceInterface must not require them.
    test(
      'DEV-01b: DeviceInterface allows sparse devices with optional metadata defaulting to null',
      () {
        final minimal = DeviceInterface(id: 'sensor.uptime');

        expect(minimal.id, 'sensor.uptime');
        expect(minimal.name, isNull);
        expect(minimal.desc, isNull);
        expect(minimal.stateType, isNull);
        expect(minimal.read, isNull);
        expect(minimal.write, isNull);
        expect(minimal.role, isNull);
        expect(minimal.min, isNull);
        expect(minimal.max, isNull);
        expect(minimal.step, isNull);
      },
    );

    // What: Verifies IobrokerObject inherits and exposes all promoted
    //       DeviceInterface metadata fields without shadowing them.
    // Why:  Ensures existing ioBroker objects remain compatible when consumed
    //       through the backend-agnostic DeviceInterface supertype.
    test(
      'DEV-01c: IobrokerObject inherits all promoted DeviceInterface metadata fields',
      () {
        final DeviceInterface iobDevice = IobrokerObject(
          id: 'zigbee.0.lamp.level',
          name: 'Desk Lamp',
          parent: 'zigbee.0.lamp',
          desc: 'Brightness level',
          stateType: 'number',
          read: true,
          write: true,
          role: 'level.dimmer',
          min: 0,
          max: 100,
          step: 5,
        );

        expect(iobDevice.id, 'zigbee.0.lamp.level');
        expect(iobDevice.name, 'Desk Lamp');
        expect(iobDevice.desc, 'Brightness level');
        expect(iobDevice.stateType, 'number');
        expect(iobDevice.read, isTrue);
        expect(iobDevice.write, isTrue);
        expect(iobDevice.role, 'level.dimmer');
        expect(iobDevice.min, 0);
        expect(iobDevice.max, 100);
        expect(iobDevice.step, 5);
      },
    );
  });
}
