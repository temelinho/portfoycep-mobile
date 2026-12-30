import 'package:portfoycep/models/city.dart';
import 'package:portfoycep/models/office.dart';

const cities = [
  City(
    id: '34',
    name: 'İstanbul',
    districts: [District(id: '34-kadikoy', name: 'Kadıköy')],
  ),
  City(
    id: '44',
    name: 'Malatya',
    districts: [
      District(id: '44-battalgazi', name: 'Battalgazi'),
      District(id: '44-yesilyurt', name: 'Yeşilyurt'),
    ],
  ),
];

const yilmazEmlak = Office(
  id: 'o1',
  name: 'Yılmaz Emlak',
  phone: '04221234567',
  address: 'İnönü Caddesi No: 1',
  cityId: '44',
  districtId: '44-battalgazi',
  ownerId: 'u1',
);
