/// Attribution for bundled destination photos (Wikimedia Commons).
/// Shown in Settings -> About & photo credits, and in CREDITS.md.
class PhotoCredit {
  const PhotoCredit(this.subject, this.author, this.license, this.source);

  final String subject;
  final String author;
  final String license;
  final String source;
}

const photoCredits = <PhotoCredit>[
  PhotoCredit(
    'Angkor Wat at sunrise',
    'Vladimir Pankratov',
    'CC BY-SA 2.0',
    'https://commons.wikimedia.org/wiki/File:Sunrise_at_Angkor_Wat_Cambodia.jpg',
  ),
  PhotoCredit(
    'Bayon tower faces',
    'Photo Dharma from Penang, Malaysia',
    'CC BY 2.0',
    'https://commons.wikimedia.org/wiki/File:Angkor_-_Bayon_-_004_Tower_Faces_(8581824754).jpg',
  ),
  PhotoCredit(
    'Ta Prohm',
    'Devajyoti Sarkar',
    'CC BY 4.0',
    'https://commons.wikimedia.org/wiki/File:Ta_Prohm_under_a_tree.jpg',
  ),
  PhotoCredit(
    'Royal Palace, Phnom Penh',
    'Hanay',
    'CC BY-SA 3.0',
    'https://commons.wikimedia.org/wiki/File:Royal_Palace,_Phnom_Penh_Cambodia_1.jpg',
  ),
  PhotoCredit(
    'Lazy Beach, Koh Rong Sanloem',
    'Treehill',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:Lazy_Beach,_Koh_Rong_Sanloem.jpg',
  ),
  PhotoCredit(
    'Sunset boat on the Kampot River',
    'Adam Jones from Kelowna, BC, Canada',
    'CC BY-SA 2.0',
    'https://commons.wikimedia.org/wiki/File:Sunset_Boat_along_Kampot_River_-_Kampot_-_Cambodia_(48528860111).jpg',
  ),
  PhotoCredit(
    'Fishing boat off Kep',
    'PsamatheM',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:Fishing_Boat_off_Kep,_Cambodia.jpg',
  ),
  PhotoCredit(
    'Floating village on the Tonlé Sap',
    'Christophe95',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:Floating_village_on_the_Tonl%C3%A9_Sap_3.jpg',
  ),
  PhotoCredit(
    'Bamboo train, Battambang',
    'Marcel40chaudron',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:Bamboo_train_Battambang.jpg',
  ),
  PhotoCredit(
    'Bousra Waterfall, Mondulkiri',
    'Kiensvay',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:Bousra_Waterfall.jpg',
  ),
];
