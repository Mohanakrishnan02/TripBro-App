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
    City('Kolkata', 'West Bengal', 22.5726, 88.3639, stationCode: 'HWH'),
    City('Pune', 'Maharashtra', 18.5204, 73.8567, stationCode: 'PUNE'),
    City('Ahmedabad', 'Gujarat', 23.0225, 72.5714, stationCode: 'ADI'),
    City('Jaipur', 'Rajasthan', 26.9124, 75.7873, stationCode: 'JP'),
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
        Stay('ooty_zostel', 'Zostel Ooty (hostel)', 'Near Ooty Lake', 1100, 4.6, {'ooty_lake', 'botanical', 'doddabetta'}, type: StayType.hostel, amenities: ['Wi‑Fi', 'Common kitchen', 'Lockers'], freeCancellation: true, reviewCount: 412, vibes: ['solo-friendly', 'backpacker']),
        Stay('ooty_hill', 'Hilltop Lodge', 'Charing Cross', 1800, 4.2, {'ooty_lake', 'botanical', 'doddabetta', 'coonoor'}, type: StayType.lodge, amenities: ['Parking', 'Hot water'], freeCancellation: true, reviewCount: 188, vibes: ['quiet', 'couple-friendly']),
        Stay('ooty_fern', 'Sterling Fern Hill', 'Fern Hill', 4200, 4.5, {'ooty_lake', 'botanical', 'doddabetta', 'pykara', 'coonoor'}, type: StayType.resort, amenities: ['Breakfast', 'Pool', 'Wi‑Fi'], freeCancellation: false, reviewCount: 920, vibes: ['family']),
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
        Stay('goa_zostel', 'Backpacker hostel, Anjuna', 'North Goa', 900, 4.5, {'baga', 'fort_aguada'}, type: StayType.hostel, amenities: ['Wi‑Fi', 'Café', 'Events'], freeCancellation: true, reviewCount: 860, vibes: ['solo-friendly', 'party']),
        Stay('goa_mid', 'Calangute Guesthouse', 'Calangute', 2200, 4.2, {'baga', 'fort_aguada', 'basilica'}, type: StayType.lodge, amenities: ['AC', 'Wi‑Fi'], freeCancellation: true, reviewCount: 240, vibes: ['couple-friendly']),
        Stay('goa_south', 'Palolem Beach Huts', 'South Goa', 1800, 4.4, {'palolem'}, type: StayType.homestay, amenities: ['Beach access', 'Café'], freeCancellation: false, reviewCount: 310, vibes: ['quiet', 'solo-friendly']),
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
        Stay('pdy_hostel', 'Backpacker hostel, White Town', 'White Town', 800, 4.4, {'promenade', 'whitetown'}, type: StayType.hostel, amenities: ['Wi‑Fi', 'Cycles', 'Common kitchen'], freeCancellation: true, reviewCount: 505, vibes: ['solo-friendly', 'female-safe']),
        Stay('pdy_heritage', 'Heritage guesthouse', 'French Quarter', 3200, 4.6, {'promenade', 'whitetown', 'auroville', 'paradise'}, type: StayType.homestay, amenities: ['Heritage room', 'Breakfast'], freeCancellation: true, reviewCount: 178, vibes: ['quiet', 'couple-friendly']),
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
        Stay('mdu_budget', 'Temple-street lodge', 'West Masi Street', 700, 4.0, {'meenakshi', 'thirumalai', 'gandhi'}, type: StayType.lodge, amenities: ['Walking distance', 'Hot water'], freeCancellation: true, reviewCount: 96, vibes: ['budget', 'solo-friendly']),
        Stay('mdu_mid', 'Heritage hotel near Meenakshi Temple', 'Meenakshi Temple area', 2600, 4.5, {'meenakshi', 'thirumalai', 'gandhi', 'alagar'}, type: StayType.resort, amenities: ['Breakfast', 'AC', 'Wi‑Fi'], freeCancellation: true, reviewCount: 640, vibes: ['family']),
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
        Stay('mun_homestay', 'Tea-estate homestay', 'Old Munnar', 1500, 4.5, {'tea_museum', 'mattupetty', 'top_station'}, type: StayType.homestay, amenities: ['Home food', 'Views', 'Wi‑Fi'], freeCancellation: true, reviewCount: 225, vibes: ['quiet', 'female-safe']),
        Stay('mun_resort', 'Hill resort', 'Chithirapuram', 4800, 4.4, {'tea_museum', 'eravikulam', 'mattupetty', 'top_station'}, type: StayType.resort, amenities: ['Spa', 'Restaurant', 'Parking'], freeCancellation: false, reviewCount: 710, vibes: ['family', 'couple-friendly']),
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
    const Destination(
      city: City('Jaipur', 'Rajasthan', 26.9124, 75.7873, stationCode: 'JP'),
      tagline: 'Pink City forts & bazaars',
      bestSeason: 'Oct – Mar',
      localTransit: 'Autos, Uber, Rajasthan Roadways buses. Pink City walking tours cover the core.',
      permits: ['Dress modestly at temples and forts; some sites ban large bags.'],
      packing: ['Sunscreen', 'Comfortable shoes', 'Scarf for temples', 'Cash for bazaars'],
      spots: [
        Spot('amer', 'Amer Fort', 'Hill fort with courtyards and views.', fee: 100, groundRule: 'Go early — midday heat is intense.'),
        Spot('hawa', 'Hawa Mahal', 'Iconic five-storey facade.', fee: 50),
        Spot('city_palace', 'City Palace', 'Royal residences and museums.', fee: 200),
        Spot('jal', 'Jal Mahal viewpoint', 'Lake palace views from the embankment.', fee: null),
      ],
      stays: [
        Stay('jai_hostel', 'Old City backpacker hostel', 'Near Hawa Mahal', 700, 4.5, {'hawa', 'city_palace'}, type: StayType.hostel, amenities: ['Wi‑Fi', 'Rooftop'], freeCancellation: true, reviewCount: 540, vibes: ['solo-friendly', 'budget']),
        Stay('jai_haveli', 'Heritage haveli stay', 'Bani Park', 2800, 4.6, {'amer', 'hawa', 'city_palace', 'jal'}, type: StayType.homestay, amenities: ['Breakfast', 'Heritage'], freeCancellation: true, reviewCount: 210, vibes: ['couple-friendly']),
      ],
      food: [
        FoodPick('Breakfast', 'Pyaaz kachori & lassi', 'Rawat / local stalls', 120),
        FoodPick('Lunch', 'Dal baati churma', 'Laxmi Misthan Bhandar', 250),
        FoodPick('Snacks', 'Ghewar & namkeen', 'Johari Bazaar', 100),
        FoodPick('Dinner', 'Rajasthani thali', 'Chokhi Dhani / local', 400),
      ],
      rentals: [
        Rental('Pink City Scooters', 'bike', 4.5, 180, 450),
        Rental('Desert Self-Drive', 'car', 4.3, 95, 2000),
      ],
    ),
    const Destination(
      city: City('Manali', 'Himachal Pradesh', 32.2396, 77.1887),
      tagline: 'Himalayan valleys & Solang',
      bestSeason: 'Mar – Jun · Oct – Feb (snow)',
      localTransit: 'HRTC buses from Delhi/Chandigarh; local taxis and shared Sumos in town. Nearest rail: Joginder Nagar / Chandigarh.',
      permits: ['Rohtang / Atal Tunnel access may need e-pass in peak season — check before you leave.'],
      packing: ['Warm layers', 'Rain jacket', 'Trekking shoes', 'Motion-sickness tablets'],
      spots: [
        Spot('solang', 'Solang Valley', 'Paragliding and snow sports.', fee: null, groundRule: 'Activities priced separately.'),
        Spot('hadimba', 'Hadimba Temple', 'Cedar-forest temple.', fee: null),
        Spot('old_manali', 'Old Manali cafés', 'Riverside cafés and walks.', fee: null),
        Spot('jogini', 'Jogini Falls trek', 'Short waterfall trek from Vashisht.', fee: null),
      ],
      stays: [
        Stay('man_hostel', 'Old Manali riverside hostel', 'Old Manali', 900, 4.6, {'old_manali', 'hadimba', 'jogini'}, type: StayType.hostel, amenities: ['Common kitchen', 'Wi‑Fi'], freeCancellation: true, reviewCount: 680, vibes: ['solo-friendly', 'backpacker']),
        Stay('man_home', 'Vashisht homestay', 'Vashisht', 1600, 4.5, {'jogini', 'solang', 'hadimba'}, type: StayType.homestay, amenities: ['Hot water', 'Views'], freeCancellation: true, reviewCount: 190, vibes: ['quiet', 'female-safe']),
      ],
      food: [
        FoodPick('Breakfast', 'Paratha & Himachali chai', 'Old Manali cafés', 150),
        FoodPick('Lunch', 'Siddu / thukpa', 'Local dhabas', 200),
        FoodPick('Snacks', 'Momos', 'Mall Road stalls', 100),
        FoodPick('Dinner', 'Trout / wood-fired pizza', 'Café scene', 450),
      ],
      rentals: [
        Rental('Manali Bike Rentals', 'bike', 4.7, 520, 800),
        Rental('Valley Jeeps', 'car', 4.4, 140, 2800),
      ],
    ),
    const Destination(
      city: City('Rishikesh', 'Uttarakhand', 30.0869, 78.2676, stationCode: 'RKSH'),
      tagline: 'Ganga, yoga & adventure',
      bestSeason: 'Sep – Nov · Feb – Apr',
      localTransit: 'Shared autos between Laxman Jhula and Ram Jhula; walk the lanes. Rail head: Rishikesh / Haridwar.',
      permits: ['Rafting operators need valid permits; alcohol is restricted in the municipal area.'],
      packing: ['Modest clothes for ashrams', 'Quick-dry layers', 'Slip-ons', 'Reusable bottle'],
      spots: [
        Spot('laxman', 'Laxman Jhula & cafés', 'Suspension bridge and viewpoint cafés.', fee: null),
        Spot('beatles', 'Beatles Ashram', 'Abandoned ashram with street art.', fee: 150),
        Spot('triveni', 'Triveni Ghat aarti', 'Evening Ganga aarti.', fee: null),
        Spot('raft', 'River rafting stretch', 'White-water runs (seasonal).', fee: 800, groundRule: 'Book licensed operators only.'),
      ],
      stays: [
        Stay('rish_hostel', 'Tapovan backpacker hostel', 'Tapovan', 800, 4.6, {'laxman', 'beatles'}, type: StayType.hostel, amenities: ['Yoga deck', 'Café'], freeCancellation: true, reviewCount: 720, vibes: ['solo-friendly', 'female-safe']),
        Stay('rish_ashram', 'Ganga-view ashram stay', 'Ram Jhula', 1200, 4.4, {'triveni', 'laxman'}, type: StayType.homestay, amenities: ['Meals', 'Quiet'], freeCancellation: false, reviewCount: 150, vibes: ['quiet']),
      ],
      food: [
        FoodPick('Breakfast', 'Paratha & filter coffee', 'Laxman Jhula cafés', 150),
        FoodPick('Lunch', 'Thali / Israeli plates', 'Tapovan', 250),
        FoodPick('Snacks', 'Chai & pakora', 'Ghat stalls', 80),
        FoodPick('Dinner', 'Wood-oven pizza / Ayurvedic meals', 'Café stretch', 400),
      ],
      rentals: [
        Rental('Ganga Scooter Hire', 'bike', 4.5, 200, 400),
      ],
    ),
    // ---- International (budget solo favourites from India) -----------------
    const Destination(
      city: City('Kathmandu', 'Bagmati', 27.7172, 85.3240),
      tagline: 'Temples, thukpa & mountain gateways',
      bestSeason: 'Oct – Nov · Mar – Apr',
      country: 'Nepal',
      scope: TripScope.international,
      localTransit: 'Taxis and ride apps in the valley; tourist buses to Pokhara. Walk Thamel.',
      permits: ['Indian citizens: carry passport/voter ID. TIMS / park permits needed for treks.'],
      packing: ['Passport / ID', 'Warm layer', 'Cash NPR', 'Comfortable shoes'],
      spots: [
        Spot('durbar', 'Kathmandu Durbar Square', 'Historic palace square.', fee: 1000),
        Spot('boudha', 'Boudhanath Stupa', 'Giant stupa and monasteries.', fee: 400),
        Spot('swayam', 'Swayambhunath', 'Monkey Temple hill views.', fee: 200),
        Spot('patan', 'Patan Durbar Square', 'Artisans and courtyards.', fee: 1000),
      ],
      stays: [
        Stay('ktm_hostel', 'Thamel backpacker hostel', 'Thamel', 900, 4.6, {'durbar', 'boudha', 'swayam'}, type: StayType.hostel, amenities: ['Common kitchen', 'Wi‑Fi'], freeCancellation: true, reviewCount: 910, vibes: ['solo-friendly', 'backpacker']),
        Stay('ktm_guest', 'Garden guesthouse', 'Thamel fringe', 1800, 4.4, {'durbar', 'patan', 'swayam'}, type: StayType.lodge, amenities: ['Breakfast', 'Quiet'], freeCancellation: true, reviewCount: 260, vibes: ['quiet']),
      ],
      food: [
        FoodPick('Breakfast', 'Tibetan bread & eggs', 'Thamel cafés', 200),
        FoodPick('Lunch', 'Dal bhat', 'Local bhojanalaya', 250),
        FoodPick('Snacks', 'Momos', 'Street stalls', 120),
        FoodPick('Dinner', 'Newari set / thukpa', 'Thamel', 400),
      ],
      rentals: [
        Rental('Valley Bike Hire', 'bike', 4.4, 110, 700),
      ],
    ),
    const Destination(
      city: City('Bangkok', 'Bangkok', 13.7563, 100.5018),
      tagline: 'Street food capital of SE Asia',
      bestSeason: 'Nov – Feb',
      country: 'Thailand',
      scope: TripScope.international,
      localTransit: 'BTS / MRT, river boats, Grab. Walkable around Khao San and Ari.',
      permits: ['Visa exemption for many Indian passports on short stays — verify current rules before you fly.'],
      packing: ['Passport', 'Light cottons', 'Power bank', 'Universal adaptor'],
      spots: [
        Spot('grand', 'Grand Palace & Wat Pho', 'Iconic temples (dress code).', fee: 500, groundRule: 'Cover shoulders and knees.'),
        Spot('chatuchak', 'Chatuchak Weekend Market', 'Massive weekend market.', fee: null),
        Spot('chinatown', 'Yaowarat Chinatown', 'Night street food.', fee: null),
        Spot('ayutthaya', 'Ayutthaya day trip', 'Ancient capital ruins.', fee: 50),
      ],
      stays: [
        Stay('bkk_hostel', 'Khao San capsule hostel', 'Khao San', 1100, 4.5, {'grand', 'chinatown'}, type: StayType.hostel, amenities: ['AC', 'Lockers'], freeCancellation: true, reviewCount: 1400, vibes: ['solo-friendly', 'party']),
        Stay('bkk_mid', 'Ari boutique lodge', 'Ari', 2800, 4.6, {'chatuchak', 'grand'}, type: StayType.lodge, amenities: ['BTS nearby', 'Café'], freeCancellation: true, reviewCount: 380, vibes: ['quiet', 'couple-friendly']),
      ],
      food: [
        FoodPick('Breakfast', 'Jok / coffee', 'Ari cafés', 200),
        FoodPick('Lunch', 'Boat noodles / pad thai', 'Street stalls', 250),
        FoodPick('Snacks', 'Mango sticky rice', 'Orchard stalls', 180),
        FoodPick('Dinner', 'Yaowarat seafood', 'Chinatown', 600),
      ],
      rentals: [
        Rental('Grab scooter (with licence)', 'bike', 4.2, 80, 600),
      ],
    ),
    const Destination(
      city: City('Colombo', 'Western', 6.9271, 79.8612),
      tagline: 'Sri Lanka gateway — forts & curry',
      bestSeason: 'Dec – Mar (west/south)',
      country: 'Sri Lanka',
      scope: TripScope.international,
      localTransit: 'PickMe / Uber, buses, coastal train. Fort is walkable.',
      permits: ['Passport required. ETA / visa rules change — check before booking flights.'],
      packing: ['Passport', 'Modest temple wear', 'Sunscreen', 'Adapter'],
      spots: [
        Spot('ganga', 'Gangaramaya Temple', 'Busy city temple complex.', fee: null),
        Spot('galle_face', 'Galle Face Green', 'Ocean promenade at sunset.', fee: null),
        Spot('pettah', 'Pettah Market', 'Chaotic wholesale bazaar.', fee: null),
        Spot('galle', 'Galle Fort day trip', 'UNESCO fort town down the coast.', fee: null),
      ],
      stays: [
        Stay('cmb_hostel', 'Fort backpacker hostel', 'Colombo Fort', 1000, 4.4, {'ganga', 'galle_face', 'pettah'}, type: StayType.hostel, amenities: ['Wi‑Fi', 'Café'], freeCancellation: true, reviewCount: 320, vibes: ['solo-friendly', 'budget']),
        Stay('cmb_guest', 'Bambalapitiya guesthouse', 'Bambalapitiya', 2200, 4.5, {'galle_face', 'galle'}, type: StayType.lodge, amenities: ['AC', 'Breakfast'], freeCancellation: true, reviewCount: 140, vibes: ['quiet']),
      ],
      food: [
        FoodPick('Breakfast', 'Hoppers & sambol', 'Local cafés', 200),
        FoodPick('Lunch', 'Rice & curry', 'Hotel de Pilawoos / local', 350),
        FoodPick('Snacks', 'Kottu', 'Street stalls', 250),
        FoodPick('Dinner', 'Seafood by the fort', 'Galle Face area', 700),
      ],
      rentals: [
        Rental('Coastal scooter hire', 'bike', 4.3, 90, 800),
      ],
    ),
    const Destination(
      city: City('Dubai', 'Dubai', 25.2048, 55.2708),
      tagline: 'Desert city on a budget (if you plan)',
      bestSeason: 'Nov – Mar',
      country: 'UAE',
      scope: TripScope.international,
      localTransit: 'Metro, tram, Careem/Uber. Deira and Bur Dubai are budget bases.',
      permits: ['Visa on arrival / e-visa rules for Indian passports — confirm before travel. Dress modestly in malls and mosques.'],
      packing: ['Passport', 'Light layers + one warm for AC', 'Comfortable shoes'],
      spots: [
        Spot('old_dubai', 'Al Fahidi & Creek abra', 'Old Dubai lanes and water crossings.', fee: 2),
        Spot('marina', 'Dubai Marina walk', 'Evening waterfront stroll.', fee: null),
        Spot('desert', 'Desert safari (shared)', 'Dunes and camp dinner.', fee: 1500),
        Spot('museum', 'Museum of the Future (optional)', 'Iconic architecture — book ahead.', fee: 149),
      ],
      stays: [
        Stay('dxb_hostel', 'Deira capsule hostel', 'Deira', 1800, 4.3, {'old_dubai'}, type: StayType.hostel, amenities: ['Metro nearby', 'AC'], freeCancellation: true, reviewCount: 510, vibes: ['solo-friendly', 'budget']),
        Stay('dxb_hotel', 'Bur Dubai value hotel', 'Bur Dubai', 3500, 4.4, {'old_dubai', 'marina'}, type: StayType.lodge, amenities: ['Breakfast', 'Metro'], freeCancellation: true, reviewCount: 890, vibes: ['couple-friendly']),
      ],
      food: [
        FoodPick('Breakfast', 'Manakeesh / karak', 'Cafeterias', 150),
        FoodPick('Lunch', 'Biryani / shawarma', 'Deira', 250),
        FoodPick('Snacks', 'Kunafa', 'Dessert cafés', 180),
        FoodPick('Dinner', 'Shared desert camp buffet', 'Safari operator', 800),
      ],
      rentals: [
        Rental('City car hire (licence required)', 'car', 4.2, 200, 3500),
      ],
    ),
  ];

  static List<Destination> byScope(TripScope scope) =>
      destinations.where((d) => d.scope == scope).toList();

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
