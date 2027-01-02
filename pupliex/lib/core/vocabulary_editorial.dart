/// Minimal exact-match corrections; preserve original corpus bytes and stable IDs.
const sourceEditorialCorrections = <String, (String, String)>{
  't007_04': ("Id", "cold"),
  // Confirmed by the owner on 2026-12-27. Require the exact damaged pair.
  't031_017': ("tone", "toilet"),
  't031_018': ("rica", "mirror"),
  't045_03': ("plastic storage", "plastic storage container"),
  't047_017': ("tried fish", "fried fish"),
  't052_134': ("(wristwatch", "wristwatch"),
  't052_140': ("dow tie", "bow tie"),
  't052_141': ("pelt buckle", "belt buckle"),
  't053_131': ("long-sleeved shit", "long-sleeved shirt"),
  't053_133': ("ald shoes", "old shoes"),
  't055_05': ("cuft", "cuff"),
  't061_0H': ("burn (yourself", "burn (yourself)"),
  't062_017': (
    "CPR icardiopulmonary resuscitation)",
    "CPR (cardiopulmonary resuscitation)",
  ),
  't065_126': (
    "emergency medical te77- 37 (EMT",
    "emergency medical technician (EMT)",
  ),
  't067_122': ("copy", "copy shop"),
  't071_03': ("ATM (automated", "ATM (automated teller machine)"),
  't080_012': ("20 parking", "no parking"),
  't092_011': ("PE physical education)", "PE (physical education)"),
  't101_014': ("guinea", "guinea pig"),
  't125_08': ("VCR videocassette recorder)", "VCR (videocassette recorder)"),
  't125_09': ("emote control", "remote control"),
  't126_118': ("sitcom (situation comedy", "sitcom (situation comedy)"),
  't127_01': ("New", "New Year"),
};
String correctedSourceText(String id, String text) {
  final fix = sourceEditorialCorrections[id];
  return fix != null && text == fix.$1 ? fix.$2 : text;
}
