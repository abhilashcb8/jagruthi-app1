import 'package:flutter/foundation.dart';

/// Very small bilingual string table (English / Kannada).
/// Kannada text should be proof-read by a native speaker before public release.
final ValueNotifier<String> appLang = ValueNotifier<String>('en');

const Map<String, Map<String, String>> _s = {
  'appName': {'en': 'Jagruthi', 'kn': 'ಜಾಗೃತಿ'},
  'header': {'en': 'Veterinary College Bidar', 'kn': 'ಪಶುವೈದ್ಯಕೀಯ ಮಹಾವಿದ್ಯಾಲಯ, ಬೀದರ್'},
  'footer1': {'en': 'Powered by AI-Powered Healthcare CoE', 'kn': 'AI-Powered Healthcare CoE ಸಹಯೋಗದಲ್ಲಿ'},
  'footer2': {'en': 'JSSATE Bengaluru', 'kn': 'ಜೆಎಸ್‌ಎಸ್‌ಎಟಿಇ ಬೆಂಗಳೂರು'},
  'tagline': {'en': 'Identify your livestock breed from one photo', 'kn': 'ಒಂದು ಫೋಟೋದಿಂದ ನಿಮ್ಮ ಜಾನುವಾರು ತಳಿಯನ್ನು ಗುರುತಿಸಿ'},
  'takePhoto': {'en': 'Take a photo', 'kn': 'ಫೋಟೋ ತೆಗೆಯಿರಿ'},
  'gallery': {'en': 'Choose from gallery', 'kn': 'ಗ್ಯಾಲರಿಯಿಂದ ಆಯ್ಕೆಮಾಡಿ'},
  'tipsTitle': {'en': 'For the best result', 'kn': 'ಉತ್ತಮ ಫಲಿತಾಂಶಕ್ಕಾಗಿ'},
  'tip1': {'en': 'Photograph one animal, from the side', 'kn': 'ಒಂದೇ ಪ್ರಾಣಿಯನ್ನು ಪಕ್ಕದಿಂದ ಫೋಟೋ ತೆಗೆಯಿರಿ'},
  'tip2': {'en': 'Keep the whole body in the frame', 'kn': 'ಪೂರ್ಣ ದೇಹ ಚೌಕಟ್ಟಿನಲ್ಲಿ ಇರಲಿ'},
  'tip3': {'en': 'Use daylight; avoid strong shadows', 'kn': 'ಹಗಲು ಬೆಳಕಿನಲ್ಲಿ ತೆಗೆಯಿರಿ'},
  'breedsCovered': {'en': 'Breeds covered', 'kn': 'ಒಳಗೊಂಡಿರುವ ತಳಿಗಳು'},
  'history': {'en': 'History', 'kn': 'ಹಿಂದಿನ ಫಲಿತಾಂಶಗಳು'},
  'contactDoctor': {'en': 'Contact Doctor', 'kn': 'ವೈದ್ಯರನ್ನು ಸಂಪರ್ಕಿಸಿ'},
  'analysing': {'en': 'Identifying breed…', 'kn': 'ತಳಿಯನ್ನು ಗುರುತಿಸಲಾಗುತ್ತಿದೆ…'},
  'result': {'en': 'Result', 'kn': 'ಫಲಿತಾಂಶ'},
  'confidence': {'en': 'Confidence', 'kn': 'ವಿಶ್ವಾಸಾರ್ಹತೆ'},
  'lowConf': {
    'en': 'Not sure. The animal may be a crossbreed or another breed. Please retake the photo from the side in daylight.',
    'kn': 'ಖಚಿತವಿಲ್ಲ. ಇದು ಮಿಶ್ರತಳಿ ಅಥವಾ ಬೇರೆ ತಳಿ ಇರಬಹುದು. ದಯವಿಟ್ಟು ಹಗಲು ಬೆಳಕಿನಲ್ಲಿ ಪಕ್ಕದಿಂದ ಮತ್ತೆ ಫೋಟೋ ತೆಗೆಯಿರಿ.'
  },
  'otherMatches': {'en': 'Other possible breeds', 'kn': 'ಇತರ ಸಂಭವನೀಯ ತಳಿಗಳು'},
  'retake': {'en': 'Retake photo', 'kn': 'ಮತ್ತೆ ಫೋಟೋ ತೆಗೆಯಿರಿ'},
  'species': {'en': 'Species', 'kn': 'ಜಾತಿ'},
  'type': {'en': 'Type', 'kn': 'ಉದ್ದೇಶ'},
  'origin': {'en': 'Home tract', 'kn': 'ಮೂಲ ಪ್ರದೇಶ'},
  'traits': {'en': 'How to recognise', 'kn': 'ಗುರುತಿಸುವ ಲಕ್ಷಣಗಳು'},
  'aboutBreed': {'en': 'About the breed', 'kn': 'ತಳಿಯ ಬಗ್ಗೆ'},
  'healthCheck': {'en': 'Health check', 'kn': 'ಆರೋಗ್ಯ ತಪಾಸಣೆ'},
  'vitals': {'en': 'Normal vital signs', 'kn': 'ಸಾಮಾನ್ಯ ಜೀವ ಲಕ್ಷಣಗಳು'},
  'observe': {'en': 'Observe daily', 'kn': 'ಪ್ರತಿದಿನ ಗಮನಿಸಿ'},
  'redFlags': {'en': 'Danger signs — call a vet now', 'kn': 'ಅಪಾಯದ ಲಕ್ಷಣಗಳು — ತಕ್ಷಣ ವೈದ್ಯರನ್ನು ಕರೆಯಿರಿ'},
  'redFlagTicked': {'en': 'A danger sign is ticked. Please contact a veterinarian now.', 'kn': 'ಅಪಾಯದ ಲಕ್ಷಣ ಗುರುತಿಸಲಾಗಿದೆ. ತಕ್ಷಣ ಪಶುವೈದ್ಯರನ್ನು ಸಂಪರ್ಕಿಸಿ.'},
  'vaccines': {'en': 'Vaccination reminders', 'kn': 'ಲಸಿಕೆ ಜ್ಞಾಪನೆಗಳು'},
  'disclaimer': {
    'en': 'Guidance only. Always confirm with a veterinarian.',
    'kn': 'ಇದು ಮಾರ್ಗದರ್ಶನ ಮಾತ್ರ. ಪಶುವೈದ್ಯರಿಂದ ಖಚಿತಪಡಿಸಿಕೊಳ್ಳಿ.'
  },
  'nearbyVets': {'en': 'Nearby veterinary hospitals', 'kn': 'ಹತ್ತಿರದ ಪಶು ಆಸ್ಪತ್ರೆಗಳು'},
  'nearbyVetsSub': {'en': 'Opens Google Maps near you', 'kn': 'ನಿಮ್ಮ ಹತ್ತಿರದ ನಕ್ಷೆ ತೆರೆಯುತ್ತದೆ'},
  'helpline': {'en': 'Call 1962 animal helpline', 'kn': '1962 ಪಶು ಸಹಾಯವಾಣಿಗೆ ಕರೆ ಮಾಡಿ'},
  'helplineSub': {'en': 'Mobile veterinary unit, toll free', 'kn': 'ಸಂಚಾರಿ ಪಶು ಚಿಕಿತ್ಸಾ ವಾಹನ, ಉಚಿತ'},
  'myVet': {'en': 'My veterinarian', 'kn': 'ನನ್ನ ಪಶುವೈದ್ಯರು'},
  'myVetEmpty': {'en': 'Save your local vet\'s number for one-tap calls', 'kn': 'ನಿಮ್ಮ ಸ್ಥಳೀಯ ಪಶುವೈದ್ಯರ ಸಂಖ್ಯೆ ಉಳಿಸಿ'},
  'save': {'en': 'Save', 'kn': 'ಉಳಿಸಿ'},
  'call': {'en': 'Call', 'kn': 'ಕರೆ'},
  'edit': {'en': 'Edit', 'kn': 'ಬದಲಿಸಿ'},
  'vetName': {'en': 'Name', 'kn': 'ಹೆಸರು'},
  'vetPhone': {'en': 'Phone number', 'kn': 'ದೂರವಾಣಿ ಸಂಖ್ಯೆ'},
  'collegeContact': {'en': 'Veterinary College Bidar', 'kn': 'ಪಶುವೈದ್ಯಕೀಯ ಮಹಾವಿದ್ಯಾಲಯ, ಬೀದರ್'},
  'collegeContactSub': {'en': 'Teaching Veterinary Clinical Complex', 'kn': 'ಬೋಧನಾ ಪಶು ಚಿಕಿತ್ಸಾ ಸಂಕೀರ್ಣ'},
  'noHistory': {'en': 'No identifications yet', 'kn': 'ಇನ್ನೂ ಯಾವುದೇ ಫಲಿತಾಂಶಗಳಿಲ್ಲ'},
  'clear': {'en': 'Clear', 'kn': 'ಅಳಿಸಿ'},
  'error': {'en': 'Could not read the photo. Please try again.', 'kn': 'ಫೋಟೋ ಓದಲು ಆಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.'},
  'cantOpen': {'en': 'Could not open. Please check your phone settings.', 'kn': 'ತೆರೆಯಲು ಆಗಲಿಲ್ಲ.'},
  'beta': {'en': 'Beta', 'kn': 'ಬೀಟಾ'},
};

String tr(String key) => _s[key]?[appLang.value] ?? _s[key]?['en'] ?? key;

/// Pick the right language from a {"en": "...", "kn": "..."} map in the knowledge base.
String loc(dynamic m) {
  if (m is Map) return (m[appLang.value] ?? m['en'] ?? '').toString();
  return m?.toString() ?? '';
}
