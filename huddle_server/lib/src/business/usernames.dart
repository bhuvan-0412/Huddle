import 'dart:math';

const _colours = [
  'Blue', 'Green', 'Golden', 'Silver', 'Purple', 'Orange', 'Pink', 'Red', //
  'Amber', 'Coral', 'Indigo', 'Teal',
];
const _things = [
  'Mango', 'Peacock', 'Kite', 'Tiger', 'Lotus', 'Parrot', 'Guava', 'Comet', //
  'Falcon', 'Jasmine', 'Otter', 'Banyan', 'Lychee', 'Drum', 'Lantern',
];

/// A friendly generated name such as "Blue Mango 42".
String generateUsername(Random random) =>
    '${_colours[random.nextInt(_colours.length)]} '
    '${_things[random.nextInt(_things.length)]} ${10 + random.nextInt(990)}';
