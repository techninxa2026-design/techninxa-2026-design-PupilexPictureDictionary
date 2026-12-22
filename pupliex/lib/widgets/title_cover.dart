import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Curated title-specific pictorial navigation covers. These symbolic
/// compositions are not word-level illustrations or graded picture cues.
typedef CoverMotifs = (IconData, IconData);
const topicCoverMotifs = <String, CoverMotifs>{
  "a classroom": (Icons.school, Icons.edit),
  "personal information": (Icons.badge, Icons.person),
  "school": (Icons.school, Icons.menu_book),
  "studying": (Icons.menu_book, Icons.edit),
  "everyday conversation": (Icons.forum, Icons.chat_bubble),
  "the telephone": (Icons.phone, Icons.dialpad),
  "weather": (Icons.wb_sunny, Icons.cloud),
  "describing things": (Icons.category, Icons.straighten),
  "colors": (Icons.palette, Icons.brush),
  "prepositions": (Icons.view_in_ar, Icons.arrow_forward),
  "numbers and measurements": (Icons.straighten, Icons.calculate),
  "time": (Icons.schedule, Icons.watch),
  "the calendar": (Icons.calendar_month, Icons.event),
  "money": (Icons.payments, Icons.paid),
  "shopping": (Icons.shopping_bag, Icons.shopping_cart),
  "age and physical description": (Icons.person, Icons.straighten),
  "describing hair": (Icons.face, Icons.content_cut),
  "family": (Icons.family_restroom, Icons.home),
  "daily routines": (Icons.alarm, Icons.coffee),
  "life events": (Icons.favorite, Icons.cake),
  "feelings": (Icons.sentiment_satisfied, Icons.sentiment_dissatisfied),
  "a graduation": (Icons.school, Icons.workspace_premium),
  "places to live": (Icons.apartment, Icons.home),
  "finding a home": (Icons.home, Icons.search),
  "apartments": (Icons.apartment, Icons.key),
  "a house": (Icons.house, Icons.door_front_door),
  "a yard": (Icons.yard, Icons.grass),
  "a kitchen": (Icons.kitchen, Icons.restaurant),
  "a dining area": (Icons.table_restaurant, Icons.restaurant),
  "a living room": (Icons.chair, Icons.tv),
  "a bathroom": (Icons.bathtub, Icons.shower),
  "a bedroom": (Icons.bed, Icons.light),
  "a children's bedroom": (Icons.crib, Icons.toys),
  "housework": (Icons.cleaning_services, Icons.home),
  "cleaning supplies": (Icons.cleaning_services, Icons.water_drop),
  "household problems and repairs": (Icons.plumbing, Icons.build),
  "fruit": (Icons.apple, Icons.local_grocery_store),
  "vegetables": (Icons.eco, Icons.restaurant),
  "meat and poultry": (Icons.restaurant, Icons.set_meal),
  "deli and seafood": (Icons.set_meal, Icons.storefront),
  "the market": (Icons.storefront, Icons.shopping_basket),
  "containers and packaged foods": (Icons.inventory_2, Icons.local_drink),
  "weights and measures": (Icons.scale, Icons.straighten),
  "food preparation": (Icons.restaurant, Icons.microwave),
  "kitchen utensils": (Icons.restaurant, Icons.soup_kitchen),
  "fast food": (Icons.fastfood, Icons.local_drink),
  "a coffee shop menu": (Icons.coffee, Icons.menu_book),
  "a restaurant": (Icons.restaurant, Icons.table_restaurant),
  "clothing i": (Icons.checkroom, Icons.person),
  "clothing ii": (Icons.dry_cleaning, Icons.checkroom),
  "clothing iii": (Icons.checkroom, Icons.umbrella),
  "shoes and accessories": (Icons.watch, Icons.shopping_bag),
  "describing clothes": (Icons.checkroom, Icons.palette),
  "doing the laundry": (Icons.local_laundry_service, Icons.dry_cleaning),
  "sewing and alterations": (Icons.content_cut, Icons.checkroom),
  "the body": (Icons.accessibility_new, Icons.favorite),
  "personal hygiene": (Icons.soap, Icons.bathtub),
  "symptoms and injuries": (Icons.healing, Icons.thermostat),
  "illnesses and medical conditions": (Icons.sick, Icons.medication),
  "health care": (Icons.medical_services, Icons.favorite),
  "medical emergencies": (Icons.emergency, Icons.medical_services),
  "first aid": (Icons.healing, Icons.medical_services),
  "clinics": (Icons.local_hospital, Icons.event),
  "medical and dental exams": (Icons.monitor_heart, Icons.medical_services),
  "a hospital": (Icons.local_hospital, Icons.bed),
  "city streets": (Icons.location_city, Icons.directions_walk),
  "an intersection": (Icons.traffic, Icons.directions_car),
  "a mall": (Icons.shopping_bag, Icons.apartment),
  "a childcare center": (Icons.child_care, Icons.toys),
  "u.s. mail": (Icons.mail, Icons.local_post_office),
  "a bank": (Icons.account_balance, Icons.payments),
  "a library": (Icons.local_library, Icons.menu_book),
  "the legal system": (Icons.gavel, Icons.account_balance),
  "crime": (Icons.policy, Icons.lock),
  "public safety": (Icons.local_police, Icons.verified_user),
  "emergencies and natural disasters": (Icons.warning, Icons.flood),
  "public transportation": (Icons.directions_bus, Icons.train),
  "prepositions of motion": (Icons.directions_walk, Icons.arrow_forward),
  "cars and trucks": (Icons.directions_car, Icons.local_shipping),
  "directions and traffic signs": (Icons.signpost, Icons.traffic),
  "parts of a car and car maintenance": (Icons.directions_car, Icons.build),
  "an airport": (Icons.local_airport, Icons.luggage),
  "a plane trip": (Icons.flight_takeoff, Icons.airline_seat_recline_normal),
  "types of schools": (Icons.school, Icons.apartment),
  "english composition": (Icons.edit_note, Icons.format_quote),
  "u.s. history": (Icons.history_edu, Icons.flag),
  "u.s. government and citizenship": (Icons.account_balance, Icons.flag),
  "geography": (Icons.terrain, Icons.map),
  "mathematics": (Icons.calculate, Icons.functions),
  "science": (Icons.science, Icons.biotech),
  "music": (Icons.music_note, Icons.piano),
  "more school subjects": (Icons.auto_stories, Icons.science),
  "north america and central america": (Icons.public, Icons.map),
  "the world": (Icons.public, Icons.language),
  "energy and the environment": (Icons.solar_power, Icons.eco),
  "the universe": (Icons.rocket_launch, Icons.dark_mode),
  "trees and plants": (Icons.park, Icons.grass),
  "flowers": (Icons.local_florist, Icons.yard),
  "marine life, amphibians, and reptiles": (Icons.set_meal, Icons.water),
  "birds, insects, and arachnids": (Icons.flutter_dash, Icons.bug_report),
  "domestic animals and rodents": (Icons.pets, Icons.home),
  "mammals": (Icons.pets, Icons.forest),
  "jobs and occupations, a-h": (Icons.engineering, Icons.medical_services),
  "jobs and occupations, h-w": (Icons.construction, Icons.local_shipping),
  "job skills": (Icons.handyman, Icons.checklist),
  "job search": (Icons.work, Icons.search),
  "an office": (Icons.desk, Icons.description),
  "computers": (Icons.computer, Icons.keyboard),
  "a hotel": (Icons.hotel, Icons.luggage),
  "a factory": (Icons.factory, Icons.precision_manufacturing),
  "job safety": (Icons.health_and_safety, Icons.construction),
  "farming and ranching": (Icons.agriculture, Icons.grass),
  "construction": (Icons.construction, Icons.engineering),
  "tools and building supplies": (Icons.handyman, Icons.hardware),
  "places to go": (Icons.place, Icons.map),
  "the park and playground": (Icons.park, Icons.sports_soccer),
  "outdoor recreation": (Icons.hiking, Icons.forest),
  "the beach": (Icons.beach_access, Icons.waves),
  "sports verbs": (Icons.directions_run, Icons.sports),
  "team sports": (Icons.sports_soccer, Icons.sports_basketball),
  "individual sports": (Icons.sports_tennis, Icons.directions_run),
  "winter sports and water sports": (Icons.downhill_skiing, Icons.surfing),
  "sports equipment": (Icons.sports_tennis, Icons.sports_baseball),
  "hobbies and games": (Icons.sports_esports, Icons.palette),
  "electronics and photography": (Icons.photo_camera, Icons.headphones),
  "entertainment": (Icons.theaters, Icons.movie),
  "holidays": (Icons.celebration, Icons.calendar_month),
  "a party": (Icons.cake, Icons.celebration),
};
const activityCoverMotifs = <String, CoverMotifs>{
  "mixed": (Icons.shuffle, Icons.category),
  "review": (Icons.history, Icons.check_circle),
  "daily": (Icons.calendar_today, Icons.bolt),
  "picture": (Icons.image, Icons.quiz),
  "find": (Icons.image_search, Icons.search),
  "listen": (Icons.headphones, Icons.hearing),
  "tiles": (Icons.abc, Icons.extension),
  "typing": (Icons.keyboard, Icons.edit),
  "scene": (Icons.travel_explore, Icons.landscape),
  "lightning": (Icons.timer, Icons.bolt),
  "flashcards": (Icons.style, Icons.flip),
  "memory": (Icons.extension, Icons.psychology),
  "speak": (Icons.mic, Icons.record_voice_over),
};
CoverMotifs? topicMotifs(String title) =>
    topicCoverMotifs[title.trim().toLowerCase()];

class TitleCover extends StatelessWidget {
  final CoverMotifs motifs;
  final String title;
  const TitleCover({super.key, required this.motifs, required this.title});
  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Preview of $title',
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth, height = box.maxHeight;
            final size = (height * .76).clamp(0.0, width * .52).toDouble();
            return DecoratedBox(
              decoration: const BoxDecoration(color: Color(0xffe4f2fa)),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: width * .08,
                    top: height * .12,
                    child: Container(
                      width: size * 1.25,
                      height: size * 1.05,
                      decoration: BoxDecoration(
                        color: const Color(0xffd0e6f3),
                        borderRadius: BorderRadius.circular(size * .42),
                      ),
                    ),
                  ),
                  Positioned(
                    left: width * .14,
                    top: (height - size) / 2,
                    child: Icon(
                      motifs.$1,
                      size: size,
                      color: const Color(0xff1c648e),
                    ),
                  ),
                  Positioned(
                    right: width * .08,
                    bottom: height * .09,
                    child: Container(
                      padding: EdgeInsets.all(size * .1),
                      decoration: BoxDecoration(
                        color: const Color(0xfffff3da),
                        borderRadius: BorderRadius.circular(size * .2),
                        border: Border.all(color: const Color(0xffc4d8e5)),
                      ),
                      child: Icon(
                        motifs.$2,
                        size: size * .53,
                        color: const Color(0xff8d5929),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class ActivityCover extends StatelessWidget {
  final String activity;
  const ActivityCover({super.key, required this.activity});
  @override
  Widget build(BuildContext context) => ArtReveal(
    key: ValueKey(activity),
    child: TitleCover(
      key: ValueKey('activity-cover:$activity'),
      title: activity,
      motifs: activityCoverMotifs[activity] ?? (Icons.school, Icons.edit),
    ),
  );
}
