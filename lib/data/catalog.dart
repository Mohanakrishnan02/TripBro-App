import '../models/models.dart';

/// Demo catalog. The production catalog comes from the TripBro API
/// (Postgres + Places/OSM/Wikipedia layers); this is the offline fallback and
/// the seed data for development. Prices are indicative only.
class Catalog {
  static const origins = <City>[
    City('Chennai', 'Tamil Nadu', 13.0827, 80.2707, stationCode: 'MAS'),
    City('Bengaluru', 'Karnataka', 12.9716, 77.5946, stationCode: 'SBC'),
    City('Coimbatore', 'Tamil Nadu', 11.0168, 76.9558, stationCode: 'CBE'),
    City('Hyderabad', 'Telangana', 17.3850, 78.4867, stationCode: 'SC'),
    City('Kochi', 'Kerala', 9.9312, 76.2673, stationCode: 'ERS'),
    City('Madurai', 'Tamil Nadu', 9.9252, 78.1198, stationCode: 'MDU'),
    City('Mumbai', 'Maharashtra', 18.9400, 72.8350, stationCode: 'CSMT'),
    City('Delhi', 'Delhi', 28.6139, 77.2090, stationCode: 'NDLS'),
  ];

  static final destinations = <Destination>[
    const Destination(
      city: City('Ooty', 'Tamil Nadu', 11.4064, 76.6932, stationCode: 'UAM'),
      tagline: 'Queen of the Nilgiris',
      bestSeason: 'Oct – Jun',
      localTransit: 'Town buses from Charing Cross every ~15 min (₹15–30). Toy train Ooty ⇄ Coonoor. Prepaid auto counter near the bus stand.',
      permits: [
        'TN e-Pass is mandatory for outside vehicles entering the Nilgiris — register on the official e-pass portal before you leave.',
        'Bandipur / Mudumalai forest stretch: vehicle movement is banned 9 PM – 6 AM. Plan to cross before dusk.',
        'Kalhatty / Coonoor ghat roads: 36 hairpins on Kalhatty — avoid night driving.',
      ],
      packing: ['Rain jacket', 'Warm layers', 'Motion-sickness tablets', 'Power bank', 'ID proof + e-Pass printout'],
      spots: [
        Spot('ooty_lake', 'Ooty Lake & Boat House', 'Boating and the lakeside promenade.', fee: 30, groundRule: 'Open 9 AM – 6 PM; weekends are crowded.'),
        Spot('botanical', 'Government Botanical Garden', 'Terraced gardens established in 1848.', fee: 50, groundRule: 'Best in the morning; Flower Show in May.'),
        Spot('doddabetta', 'Doddabetta Peak', 'Highest point in the Nilgiris.', fee: 10, groundRule: 'Go before 10 AM — fog rolls in by noon.'),
        Spot('pykara', 'Pykara Falls & Lake', 'Quiet waterfalls and boating on the way to Mudumalai.', fee: 20),
        Spot('coonoor', 'Coonoor Tea Estates & Sim\'s Park', 'Tea gardens and a hillside botanical park.', fee: 30),
      ],
      stays: [
        Stay('ooty_zostel', 'Zostel Ooty (hostel)', 'Near Ooty Lake', 1100, 4.6, {'ooty_lake', 'botanical', 'doddabetta'}),
        Stay('ooty_hill', 'Hilltop Lodge', 'Charing Cross', 1800, 4.2, {'ooty_lake', 'botanical', 'doddabetta', 'coonoor'}),
        Stay('ooty_fern', 'Sterling Fern Hill', 'Fern Hill', 4200, 4.5, {'ooty_lake', 'botanical', 'doddabetta', 'pykara', 'coonoor'}),
      ],
      food: [
        FoodPick('Breakfast', 'Idli, vada & filter coffee', 'Hotel Sri Venkatesh, Commercial Rd', 120),
        FoodPick('Lunch', 'Veg meals / Nilgiri biriyani', 'Shinkow\'s or local mess near the lake', 220),
        FoodPick('Snacks', 'Ooty varkey & hot tea', 'Charing Cross bakeries', 80),
        FoodPick('Dinner', 'Chettinad dishes', 'Earl\'s Secret / local diner', 350),
      ],
      rentals: [
        Rental('Nilgiri Bike Hire', 'bike', 4.8, 412, 600),
        Rental('Green Hill Riders', 'bike', 4.6, 195, 500),
        Rental('Quick Wheels Self-Drive', 'car', 4.4, 90, 2200),
      ],
    ),
    const Destination(
      city: City('Goa', 'Goa', 15.2993, 74.1240, stationCode: 'MAO'),
      tagline: 'Beaches, forts & cafés',
      bestSeason: 'Nov – Feb',
      localTransit: 'Kadamba buses between towns, GoaMiles taxi app, prepaid taxi counters at airport/rail. Scooters are the local favourite.',
      permits: [
        'Carry a valid driving licence for bike/car rentals — police checks are frequent.',
        'Helmets are mandatory for riders in Goa.',
      ],
      packing: ['Sunscreen', 'Water-resistant pouch', 'Flip-flops', 'Swimwear', 'Driving licence'],
      spots: [
        Spot('baga', 'Baga & Calangute Beach', 'The classic North Goa beach stretch.', fee: null, groundRule: 'Peak crowd 4–9 PM.'),
        Spot('fort_aguada', 'Fort Aguada', '17th-century Portuguese fort and lighthouse.', fee: null, groundRule: 'Open 9:30 AM – 6 PM.'),
        Spot('basilica', 'Basilica of Bom Jesus', 'UNESCO World Heritage church in Old Goa.', fee: null, groundRule: 'Dress modestly; shoulders and knees covered.'),
        Spot('palolem', 'Palolem Beach', 'Calm crescent beach in South Goa.', fee: null),
      ],
      stays: [
        Stay('goa_zostel', 'Backpacker hostel, Anjuna', 'North Goa', 900, 4.5, {'baga', 'fort_aguada'}),
        Stay('goa_mid', 'Calangute Guesthouse', 'Calangute', 2200, 4.2, {'baga', 'fort_aguada', 'basilica'}),
        Stay('goa_south', 'Palolem Beach Huts', 'South Goa', 1800, 4.4, {'palolem'}),
      ],
      food: [
        FoodPick('Breakfast', 'Poi bread & bhaji', 'Local bakeries', 100),
        FoodPick('Lunch', 'Goan fish thali', 'Fisherman\'s Wharf / beach shacks', 350),
        FoodPick('Snacks', 'Bebinca & cashew treats', 'Panjim market', 120),
        FoodPick('Dinner', 'Prawn curry rice', 'Beach shack', 450),
      ],
      rentals: [
        Rental('Goa Scooter Rentals', 'bike', 4.7, 560, 450),
        Rental('Coastal Wheels', 'bike', 4.4, 210, 400),
        Rental('Goa Self-Drive Cars', 'car', 4.5, 150, 1800),
      ],
    ),
    const Destination(
      city: City('Pondicherry', 'Puducherry', 11.9416, 79.8083, stationCode: 'PDY'),
      tagline: 'French quarter by the sea',
      bestSeason: 'Oct – Mar',
      localTransit: 'Auto-rickshaws (agree fare first), cycle rentals in White Town, Puducherry town buses.',
      permits: ['Liquor and alcohol rules differ from Tamil Nadu — follow local regulations.'],
      packing: ['Sunscreen', 'Cycle-friendly footwear', 'Cash for small cafés', 'Light cottons'],
      spots: [
        Spot('promenade', 'Rock Beach Promenade', 'Sunrise walks along the Bay of Bengal.', fee: null),
        Spot('auroville', 'Auroville & Matrimandir', 'Experimental township; Matrimandir viewing point.', fee: null, groundRule: 'Matrimandir inner chamber needs a prior booking.'),
        Spot('paradise', 'Paradise Beach', 'Boat ride to a quiet golden beach.', fee: 250, groundRule: 'Ferry runs 9 AM – 5 PM.'),
        Spot('whitetown', 'White Town & French Quarter', 'Yellow colonial buildings and cafés.', fee: null),
      ],
      stays: [
        Stay('pdy_hostel', 'Backpacker hostel, White Town', 'White Town', 800, 4.4, {'promenade', 'whitetown'}),
        Stay('pdy_heritage', 'Heritage guesthouse', 'French Quarter', 3200, 4.6, {'promenade', 'whitetown', 'auroville', 'paradise'}),
      ],
      food: [
        FoodPick('Breakfast', 'Croissants & filter coffee', 'Baker Street', 200),
        FoodPick('Lunch', 'Tamil meals / seafood', 'Local mess', 250),
        FoodPick('Snacks', 'Crepes & lassi', 'Promenade cafés', 150),
        FoodPick('Dinner', 'French-Creole cuisine', 'White Town restaurants', 500),
      ],
      rentals: [
        Rental('Pondy Scooter Hire', 'bike', 4.6, 330, 400),
        Rental('French Quarter Cycles', 'bike', 4.5, 120, 150),
      ],
    ),
    const Destination(
      city: City('Madurai', 'Tamil Nadu', 9.9252, 78.1198, stationCode: 'MDU'),
      tagline: 'Temple city that never sleeps',
      bestSeason: 'Oct – Mar',
      localTransit: 'City buses and autos; metered autos are rare — pre-agree fares. Prepaid auto counter at the railway station.',
      permits: ['Temple entry follows traditional dress codes — see spot notes.'],
      packing: ['Traditional / modest attire', 'Easy slip-on footwear', 'Water bottle', 'Small bag (cloakroom rules)'],
      spots: [
        Spot('meenakshi', 'Meenakshi Amman Temple', 'The iconic Dravidian temple complex.', fee: null, groundRule: 'Closed ~12:30–4 PM. Traditional dress; phones not allowed inside.'),
        Spot('thirumalai', 'Thirumalai Nayakkar Palace', 'Indo-Saracenic palace; light & sound show in the evening.', fee: 50),
        Spot('gandhi', 'Gandhi Memorial Museum', 'Museum in the Tamukkam Palace.', fee: null),
        Spot('alagar', 'Alagar Kovil', 'Hillside Vishnu temple north of the city.', fee: null, groundRule: 'Closed in the afternoon.'),
      ],
      stays: [
        Stay('mdu_budget', 'Temple-street lodge', 'West Masi Street', 700, 4.0, {'meenakshi', 'thirumalai', 'gandhi'}),
        Stay('mdu_mid', 'Heritage hotel near Meenakshi Temple', 'Meenakshi Temple area', 2600, 4.5, {'meenakshi', 'thirumalai', 'gandhi', 'alagar'}),
      ],
      food: [
        FoodPick('Breakfast', 'Jigarthanda & idli', 'Local diners', 100),
        FoodPick('Lunch', 'Kari dosai / mutton meals', 'Konar Mess', 250),
        FoodPick('Snacks', 'Paruthi paal & murukku', 'Temple street stalls', 70),
        FoodPick('Dinner', 'Parotta & salna', 'Late-night stalls near Meenakshi Temple', 200),
      ],
      rentals: [
        Rental('Madurai Bike Rentals', 'bike', 4.3, 140, 400),
        Rental('Pandian Self-Drive', 'car', 4.2, 85, 1800),
      ],
    ),
    const Destination(
      city: City('Munnar', 'Kerala', 10.0889, 77.0595),
      tagline: 'Tea hills of Kerala',
      bestSeason: 'Sep – Mar',
      localTransit: 'KSRTC buses from Aluva/Ernakulam, local jeeps for Top Station, autos in town. Nearest rail head: Aluva / Ernakulam.',
      permits: [
        'Eravikulam National Park: online ticket required; closed during Feb–Mar calving season.',
        'Ghat roads from Adimali: avoid night driving and watch for elephants.',
      ],
      packing: ['Rain jacket', 'Warm layers', 'Trekking shoes', 'Insect repellent'],
      spots: [
        Spot('tea_museum', 'Tea Museum & Tea Gardens', 'Tea processing history and tasting.', fee: 125),
        Spot('eravikulam', 'Eravikulam National Park', 'Home of the Nilgiri tahr.', fee: 200, groundRule: 'Closed Feb–Mar. Last entry ~3:30 PM.'),
        Spot('mattupetty', 'Mattupetty Dam', 'Boating and scenic viewpoint.', fee: 100),
        Spot('top_station', 'Top Station Viewpoint', 'Views over the Tamil Nadu plains.', fee: null),
      ],
      stays: [
        Stay('mun_homestay', 'Tea-estate homestay', 'Old Munnar', 1500, 4.5, {'tea_museum', 'mattupetty', 'top_station'}),
        Stay('mun_resort', 'Hill resort', 'Chithirapuram', 4800, 4.4, {'tea_museum', 'eravikulam', 'mattupetty', 'top_station'}),
      ],
      food: [
        FoodPick('Breakfast', 'Appam & vegetable stew', 'Homestay / local cafés', 150),
        FoodPick('Lunch', 'Kerala meals', 'Saravana Bhavan, Munnar', 220),
        FoodPick('Snacks', 'Banana chips & cardamom tea', 'Munnar market', 80),
        FoodPick('Dinner', 'Kerala parotta & beef/veg curry', 'Local restaurants', 300),
      ],
      rentals: [
        Rental('Munnar Bike Rentals', 'bike', 4.6, 220, 650),
        Rental('Hill Jeep Safari', 'car', 4.5, 310, 2500),
      ],
    ),
  ];

  static Destination? destinationByName(String name) {
    for (final d in destinations) {
      if (d.name.toLowerCase() == name.toLowerCase()) return d;
    }
    return null;
  }

  static City? cityByName(String name) {
    for (final c in origins) {
      if (c.name.toLowerCase() == name.toLowerCase()) return c;
    }
    return destinationByName(name)?.city;
  }
}
