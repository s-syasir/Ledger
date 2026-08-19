// Generic-term -> synonym groups for Ledger's search. This is the whole
// point of not having a database: search is just "expand the query with
// words that mean the same thing, then substring-match" - a glorified
// ctrl+F, but one that knows "torch" should also find "flashlight".
//
// Each inner list is a group of interchangeable terms. A query word that
// appears in a group expands to every term in that group. Words appear in
// as many groups as make sense (e.g. "cable" shows up under both the
// general electronics-cable group and more specific ones like "charging
// cable").
const List<List<String>> synonymGroups = [
  // --- Cables, chargers, power ---
  ['charger', 'charging cable', 'charging cord', 'charging brick', 'power adapter', 'wall adapter', 'power brick'],
  ['cable', 'cord', 'wire', 'lead'],
  ['usb cable', 'usb cord', 'usb-c cable', 'micro usb cable', 'lightning cable', 'type c cable', 'type-c cable'],
  ['hdmi cable', 'hdmi cord', 'video cable'],
  ['ethernet cable', 'lan cable', 'network cable', 'rj45 cable'],
  ['adapter', 'adaptor', 'converter', 'dongle'],
  ['extension cable', 'extension cord', 'extender'],
  ['battery', 'batteries', 'cell', 'cells'],
  ['battery charger', 'charging dock', 'charging station', 'charging cradle'],
  ['power bank', 'portable charger', 'battery pack'],
  ['power strip', 'surge protector', 'extension block'],
  ['power supply', 'psu', 'transformer'],
  ['solar panel', 'solar charger'],

  // --- Computers / electronics ---
  ['laptop', 'notebook computer', 'macbook', 'chromebook'],
  ['monitor', 'display', 'screen'],
  ['keyboard', 'keypad'],
  ['mouse', 'trackpad', 'trackball'],
  ['webcam', 'camera', 'web camera'],
  // "microphone" has no group at all - a bare "mic" synonym collided with
  // "Micro USB", "Comic books", etc. (same class of bug as the "id"/"note"
  // fixes above), and a single-word group adds nothing over the plain
  // substring fallback.
  ['speaker', 'speakers', 'bluetooth speaker'],
  ['headphones', 'headset', 'earphones', 'earbuds', 'earpods', 'airpods'],
  ['hard drive', 'hdd', 'ssd', 'external drive', 'storage drive'],
  ['flash drive', 'usb drive', 'usb stick', 'thumb drive', 'pen drive'],
  ['memory card', 'sd card', 'microsd card', 'micro sd card'],
  ['router', 'wifi router', 'modem', 'access point'],
  ['raspberry pi', 'rpi', 'sbc', 'single board computer'],
  ['microcontroller', 'mcu', 'arduino', 'esp32', 'esp8266', 'pico'],
  ['circuit board', 'pcb', 'board', 'breakout board'],
  ['soldering iron', 'solder gun', 'soldering kit'],
  ['multimeter', 'voltage meter', 'volt meter'],
  ['remote', 'remote control', 'clicker'],
  ['tablet', 'ipad'],
  ['phone', 'cell phone', 'smartphone', 'mobile'],
  ['smartwatch', 'smart watch', 'fitness tracker', 'watch'],
  ['case', 'cover', 'sleeve', 'pouch'],
  ['screen protector', 'tempered glass'],
  ['stand', 'holder', 'mount', 'dock'],
  ['controller', 'gamepad', 'joystick'],
  ['console', 'gaming console'],
  ['projector',],
  ['drone',],
  ['vr headset', 'virtual reality headset'],

  // --- Tools ---
  ['screwdriver', 'driver', 'screw driver'],
  ['wrench', 'spanner'],
  ['pliers', 'plier'],
  ['hammer', 'mallet'],
  ['drill', 'power drill', 'drill driver'],
  ['saw', 'hand saw'],
  ['tape measure', 'measuring tape', 'ruler'],
  ['level', 'spirit level'],
  ['knife', 'utility knife', 'box cutter', 'multitool', 'multi-tool', 'swiss army knife'],
  ['scissors', 'shears'],
  ['flashlight', 'torch', 'headlamp'],
  ['tool bag', 'tool box', 'toolbox', 'tool kit'],
  ['glue gun', 'hot glue gun'],
  ['glue', 'adhesive', 'super glue', 'epoxy'],
  ['tape', 'duct tape', 'electrical tape', 'masking tape', 'packing tape'],
  ['zip tie', 'cable tie', 'zip ties'],
  ['nails', 'screws', 'bolts', 'nuts', 'washers', 'fasteners', 'hardware'],
  ['sandpaper', 'sanding block'],
  ['gloves', 'work gloves', 'safety gloves'],
  ['goggles', 'safety glasses', 'eye protection'],
  ['ladder', 'step stool', 'stool'],
  ['extension pole', 'pole'],

  // --- Locks / security ---
  ['lock', 'padlock', 'combination lock'],
  ['u-lock', 'u lock', 'bike lock'],
  ['keys', 'key'],
  ['lockpick', 'lock pick', 'lockpicking kit', 'lock picking set'],
  ['safe', 'lockbox', 'strongbox'],

  // --- Bags / storage ---
  ['bag', 'sack', 'satchel'],
  ['backpack', 'rucksack', 'daypack'],
  ['duffel bag', 'duffle bag', 'gym bag'],
  ['pouch', 'zip pouch', 'organizer pouch'],
  ['box', 'container', 'bin', 'crate'],
  ['plastic bin', 'storage bin', 'storage box', 'tote', 'tote box'],
  ['tray', 'organizer tray'],
  ['envelope', 'envelopes'],
  ['folder', 'binder', 'file folder'],
  ['label', 'labels', 'sticker', 'stickers'],

  // --- Office / stationery ---
  ['pen', 'pens', 'ballpoint'],
  ['pencil', 'pencils'],
  ['marker', 'markers', 'sharpie', 'highlighter'],
  ['eraser', 'rubber'],
  ['notebook', 'notepad', 'journal'],
  ['paper', 'printer paper', 'stationery'],
  ['stapler', 'staples'],
  ['paperclip', 'paper clip', 'binder clip'],
  ['calculator',],
  ['scissors', 'craft scissors'],
  ['sticky notes', 'post-it', 'post it notes'],

  // --- Documents / important papers ---
  ['documents', 'papers', 'paperwork', 'files'],
  ['passport',],
  // Bare "id" deliberately excluded - two letters means it's a substring
  // of hundreds of unrelated words (grid, avoid, guide...), and since a
  // group's collision risk is shared by every term in it, it would have
  // dragged that noise onto "license" and "identification" too.
  ['identification', 'license', 'driver license', 'driving license'],
  ['certificate', 'certificates', 'diploma'],
  ['receipt', 'receipts', 'invoice'],
  ['manual', 'instructions', 'user guide', 'user manual'],
  ['warranty', 'warranty card'],
  // "note"/"notes" deliberately excluded - too generic, swallows every
  // "notebook"/"notepad" item via substring (same false-positive class as
  // the old "electronics" catch-all, see note above).
  ['cash', 'money', 'bills', 'currency'],

  // --- Personal care ---
  ['soap', 'body wash', 'hand soap'],
  ['shampoo', 'conditioner'],
  ['lotion', 'moisturizer', 'cream'],
  ['sanitizer', 'hand sanitizer', 'disinfectant'],
  ['perfume', 'cologne', 'fragrance'],
  ['oil', 'hair oil', 'essential oil'],
  ['razor', 'shaver', 'trimmer', 'clippers'],
  ['toothbrush', 'toothpaste'],
  ['nail clippers', 'nail cutter'],
  ['comb', 'brush', 'hairbrush'],
  ['deodorant', 'antiperspirant'],
  ['sunscreen', 'sunblock'],
  ['towel', 'towels'],

  // --- Medical / first aid ---
  ['first aid kit', 'medical kit'],
  ['bandage', 'bandages', 'band-aid', 'band aid', 'plaster'],
  ['medicine', 'medication', 'pills', 'tablets', 'meds'],
  ['painkillers', 'pain relief', 'ibuprofen', 'paracetamol', 'aspirin'],
  ['thermometer',],
  ['mask', 'face mask', 'surgical mask'],
  ['gloves', 'latex gloves', 'medical gloves'],
  ['vitamins', 'supplements'],

  // --- Cleaning ---
  ['cleaner', 'cleaning spray', 'disinfectant spray'],
  ['sponge', 'sponges', 'scrubber'],
  ['cloth', 'rag', 'microfiber cloth', 'wipe', 'wipes'],
  ['lint roller', 'lint brush'],
  ['detergent', 'laundry detergent', 'soap powder'],
  ['trash bags', 'garbage bags', 'bin bags'],

  // --- Clothing ---
  ['jacket', 'coat', 'windbreaker'],
  ['shirt', 'tshirt', 't-shirt', 'top'],
  ['pants', 'trousers', 'jeans'],
  ['shorts',],
  ['socks',],
  ['shoes', 'sneakers', 'boots', 'footwear'],
  ['hat', 'cap', 'beanie'],
  ['scarf',],
  ['belt',],
  ['workout clothes', 'gym clothes', 'athletic wear', 'sportswear'],

  // --- Sports / outdoor / travel ---
  ['snowboard', 'ski', 'skis'],
  ['skateboard', 'longboard'],
  ['bike', 'bicycle'],
  ['helmet',],
  ['ball', 'football', 'basketball', 'soccer ball', 'tennis ball'],
  ['racket', 'racquet'],
  ['net', 'sports net'],
  ['tent', 'camping tent'],
  ['sleeping bag',],
  ['backpack', 'hiking backpack', 'camping backpack'],
  ['water bottle', 'flask', 'thermos'],
  ['cooler', 'ice chest', 'cool box'],
  ['camping stove', 'portable stove'],
  ['compass',],
  ['binoculars',],
  ['fishing rod', 'fishing gear', 'fishing tackle'],
  ['yoga mat', 'exercise mat'],
  ['dumbbell', 'dumbbells', 'weights'],
  ['resistance band', 'resistance bands'],
  ['muscle roller', 'foam roller'],
  ['skateboard bag', 'gear bag'],
  ['ski mask', 'balaclava'],
  ['suitcase', 'luggage', 'travel bag'],
  ['adapter plug', 'travel adapter', 'plug adapter'],

  // --- Kitchen / household ---
  ['plate', 'plates', 'dish', 'dishes'],
  ['cup', 'mug', 'glass'],
  ['utensils', 'cutlery', 'silverware'],
  ['pot', 'pan', 'cookware'],
  ['container', 'tupperware', 'food storage'],
  ['bottle', 'bottles'],
  ['bulb', 'light bulb', 'lightbulb'],
  ['candle', 'candles'],
  ['batteries', 'aa battery', 'aaa battery', '9v battery'],

  // --- Jewelry / small valuables / collectibles ---
  ['jewelry', 'jewellery', 'necklace', 'bracelet', 'ring', 'earrings'],
  ['watch', 'wristwatch'],
  ['coin', 'coins'],
  ['figurine', 'figure', 'collectible', 'funko', 'funko pop'],
  ['toy', 'toys'],
  ['lego', 'lego set', 'building blocks'],
  ['rock', 'stone', 'gem', 'crystal'],
  ['card', 'cards', 'trading card', 'playing cards'],

  // --- Automotive / misc mechanical ---
  ['car charger', 'car adapter'],
  ['tire gauge', 'pressure gauge'],
  ['jumper cables', 'jump leads'],
  ['oil', 'motor oil', 'engine oil'],
  ['filter', 'air filter', 'oil filter'],
  ['spare parts', 'parts', 'components'],

  // --- Misc catch-alls that come up a lot in junk drawers ---
  // Deliberately no single generic words here (e.g. "power", "electronics")
  // - a synonym group is only worth adding if every term in it clearly
  // means the same specific thing. A too-generic word turns into a
  // location-text false-positive magnet (an early draft mapped "charger"
  // to "electronics" and it matched anything sitting in an "Electronics
  // Pouch" - 159 irrelevant results for one query).
  ['spare', 'extra', 'backup', 'duplicate'],
  ['pin', 'pins', 'badge', 'badges'],
  ['chain', 'chains'],
  ['string', 'twine', 'cord', 'rope'],
  ['magnet', 'magnets'],
  ['sticker', 'decal'],
  ['gift', 'present'],
  ['book', 'books'],
];

/// word -> the set of every term it's interchangeable with (including
/// itself), built once from [synonymGroups].
final Map<String, Set<String>> _synonymIndex = _buildIndex();

Map<String, Set<String>> _buildIndex() {
  final index = <String, Set<String>>{};
  for (final group in synonymGroups) {
    final terms = group.map((t) => t.toLowerCase()).toSet();
    for (final term in terms) {
      index.putIfAbsent(term, () => {}).addAll(terms);
    }
  }
  return index;
}

/// Expands a single lowercase word into every term it's a synonym for
/// (itself included). Words with no synonym-group entry just expand to
/// themselves - the search still falls back to a plain substring match.
Set<String> expandTerm(String word) => _synonymIndex[word] ?? {word};
