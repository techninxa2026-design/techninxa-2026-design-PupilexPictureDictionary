# Phase C: explicit renderer retirement

Owner instruction: remove the legacy renderer even while reviewed image coverage is pending. This change removes the production renderer code, not vocabulary, user data, or progress. Old Git history remains the rollback/audit source. No approval, replacement image, CI result or phase acceptance is invented.

Removed 47 production renderer files and retired 63 tests specifically exercising deleted geometry/renderer behavior. Historical commit: 4f4def5d673120639824b4ac7a9bc42d82b2198e. The prior renderer test titles were inspected; obsolete 3D projection, mesh geometry, procedural object animation and model viewer tests do not describe the new 2D runtime. Preserve independent editorial correction assertions and the voice test double. New fallback regression asserts old coordinate approvals cannot score images and no renderer directory exists. Existing signed 2D fixture, hotspot, manifest and media integrity tests remain. Mixed learning and UI tests must be adapted without dropping non-renderer behavior; full signed corpus and reviewed visual baseline gates remain required before phase acceptance/merge.

Retired renderer-specific test paths:
- pupliex/test/academic_meshes_test.dart
- pupliex/test/age_description_meshes_test.dart
- pupliex/test/anatomy_meshes_test.dart
- pupliex/test/animal_study_meshes_test.dart
- pupliex/test/apartment_meshes_test.dart
- pupliex/test/botanical_meshes_test.dart
- pupliex/test/celebration_media_meshes_test.dart
- pupliex/test/city_meshes_test.dart
- pupliex/test/civic_meshes_test.dart
- pupliex/test/classroom_learning_meshes_test.dart
- pupliex/test/cleaning_meshes_test.dart
- pupliex/test/clinical_meshes_test.dart
- pupliex/test/clothing_meshes_test.dart
- pupliex/test/community_study_meshes_test.dart
- pupliex/test/concept_meshes_test.dart
- pupliex/test/condition_meshes_test.dart
- pupliex/test/craft_media_meshes_test.dart
- pupliex/test/everyday_contrast_records_test.dart
- pupliex/test/expanded_worlds_test.dart
- pupliex/test/family_meshes_test.dart
- pupliex/test/feeling_meshes_test.dart
- pupliex/test/field_work_meshes_test.dart
- pupliex/test/finding_home_meshes_test.dart
- pupliex/test/food_meshes_test.dart
- pupliex/test/food_study_meshes_test.dart
- pupliex/test/fruit_meshes_test.dart
- pupliex/test/garden_meshes_test.dart
- pupliex/test/graduation_meshes_test.dart
- pupliex/test/hair_tool_meshes_test.dart
- pupliex/test/healthcare_meshes_test.dart
- pupliex/test/hospital_meshes_test.dart
- pupliex/test/house_meshes_test.dart
- pupliex/test/housework_meshes_test.dart
- pupliex/test/housing_place_meshes_test.dart
- pupliex/test/hygiene_meshes_test.dart
- pupliex/test/landscape_work_meshes_test.dart
- pupliex/test/laundry_meshes_test.dart
- pupliex/test/learning_celebration_meshes_test.dart
- pupliex/test/life_event_meshes_test.dart
- pupliex/test/living_room_world_test.dart
- pupliex/test/market_meshes_test.dart
- pupliex/test/meal_meshes_test.dart
- pupliex/test/mesh_geometry_cache_test.dart
- pupliex/test/mesh_only_learning_test.dart
- pupliex/test/money_meshes_test.dart
- pupliex/test/occupation_meshes_test.dart
- pupliex/test/practical_meshes_test.dart
- pupliex/test/recreation_meshes_test.dart
- pupliex/test/repair_meshes_test.dart
- pupliex/test/restaurant_meshes_test.dart
- pupliex/test/room_extra_meshes_test.dart
- pupliex/test/routine_meshes_test.dart
- pupliex/test/school_phone_meshes_test.dart
- pupliex/test/sports_venue_meshes_test.dart
- pupliex/test/symptom_meshes_test.dart
- pupliex/test/time_calendar_meshes_test.dart
- pupliex/test/tool_supply_meshes_test.dart
- pupliex/test/transport_meshes_test.dart
- pupliex/test/travel_study_meshes_test.dart
- pupliex/test/vector_art_test.dart
- pupliex/test/vegetable_meshes_test.dart
- pupliex/test/weather_meshes_test.dart
- pupliex/test/workplace_meshes_test.dart
