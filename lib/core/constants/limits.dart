/// Field limits from docs/02-functional-requirements.md, section 11.
abstract final class Limits {
  static const fullNameMin = 3;
  static const fullNameMax = 60;
  static const officeNameMin = 3;
  static const officeNameMax = 60;
  static const officeAddressMin = 10;
  static const officeAddressMax = 200;
  static const passwordMin = 8;
  static const titleMin = 10;
  static const titleMax = 80;
  static const descriptionMin = 20;
  static const descriptionMax = 2000;
  static const priceMax = 1000000000;
  static const areaMax = 100000;
  static const reasonMin = 5;
  static const noteMax = 500;
}
