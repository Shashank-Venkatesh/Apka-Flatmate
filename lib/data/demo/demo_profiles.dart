import '../../features/discover/filtering/discover_filters.dart';

class DemoProfile {
  const DemoProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.job,
    required this.location,
    required this.budget,
    required this.monthlyBudget,
    required this.moveIn,
    required this.compatibility,
    required this.bio,
    required this.tags,
    required this.avatar,
    required this.state,
    required this.city,
    this.country = 'India',
    this.locality = '',
    this.traits = const {},
  });

  final String id;
  final String name;
  final int age;
  final String job;
  final String location;
  final String budget;
  final int? monthlyBudget;
  final String moveIn;
  final int compatibility;
  final String bio;
  final List<String> tags;
  final String avatar;
  final String country;
  final String state;
  final String city;
  final String locality;
  final Map<FilterField, Set<String>> traits;
}

const demoProfiles = <DemoProfile>[
  DemoProfile(
    id: 'demo-arjun',
    name: 'Arjun',
    age: 23,
    job: 'Software Developer',
    location: 'Chennai',
    budget: '₹12,000 / month',
    monthlyBudget: 12000,
    moveIn: 'Next month',
    compatibility: 89,
    bio: 'Looking for someone chill, respectful, and comfortable sharing responsibilities.',
    tags: [
      'NON-SMOKER',
      'NIGHT OWL',
      'CLEAN WEEKLY',
      'WORKS FROM HOME',
      'VEGETARIAN',
    ],
    avatar: 'A',
    state: 'Tamil Nadu',
    city: 'Chennai',
    locality: 'Velachery',
    traits: {
      FilterField.accommodation: {'A flatmate'},
      FilterField.roomPreference: {'Private room'},
      FilterField.propertyRequirements: {
        'Furnished',
        'AC',
        'Kitchen access',
      },
      FilterField.smoking: {'Never'},
      FilterField.alcohol: {'Never'},
      FilterField.vaping: {'Never'},
      FilterField.cleaningFrequency: {'Weekly'},
      FilterField.cleaningExpectations: {
        'Shared living area',
        'Kitchen',
        'Dishes',
      },
      FilterField.sleepSchedule: {'Night owl'},
      FilterField.personality: {'Balanced'},
      FilterField.socialActivities: {'Enjoys spending time with flatmates'},
      FilterField.guestFrequency: {'Occasionally'},
      FilterField.guestPreferences: {'Comfortable with friends visiting'},
      FilterField.foodPreferences: {'Vegetarian'},
      FilterField.cooking: {'Cooks occasionally'},
      FilterField.kitchenExpectations: {'Shared kitchen'},
      FilterField.workMode: {'Work from home'},
      FilterField.workPreferences: {
        'Quiet working environment',
        'Comfortable with work calls at home',
      },
      FilterField.pets: {'Comfortable with pets'},
      FilterField.noise: {'Low noise'},
      FilterField.privacy: {'Balanced'},
      FilterField.sharedResponsibilities: {'Cleaning', 'Dishes', 'Groceries'},
    },
  ),
  DemoProfile(
    id: 'demo-meera',
    name: 'Meera',
    age: 26,
    job: 'Product Designer',
    location: 'Chennai',
    budget: '₹14,000 / month',
    monthlyBudget: 14000,
    moveIn: 'In 3 weeks',
    compatibility: 84,
    bio: 'Plants, playlists, and a calm home. Happy to split cooking and groceries.',
    tags: ['VEGAN', 'EARLY BIRD', 'SOCIAL', 'HYBRID'],
    avatar: 'M',
    state: 'Tamil Nadu',
    city: 'Chennai',
    locality: 'Adyar',
    traits: {
      FilterField.accommodation: {'A flat to share'},
      FilterField.roomPreference: {'Private room'},
      FilterField.propertyRequirements: {
        'Semi-furnished',
        'Balcony',
        'Kitchen access',
        'Pet-friendly',
      },
      FilterField.smoking: {'Never'},
      FilterField.alcohol: {'Socially'},
      FilterField.vaping: {'Never'},
      FilterField.cleaningFrequency: {'Multiple times a week'},
      FilterField.cleaningExpectations: {
        'Personal room',
        'Shared living area',
        'Kitchen',
      },
      FilterField.sleepSchedule: {'Early bird'},
      FilterField.personality: {'Balanced'},
      FilterField.socialActivities: {
        'Enjoys spending time with flatmates',
        'Likes socializing',
      },
      FilterField.guestFrequency: {'Rarely'},
      FilterField.guestPreferences: {'Wants advance notice'},
      FilterField.foodPreferences: {'Vegan'},
      FilterField.cooking: {'Cooks daily'},
      FilterField.kitchenExpectations: {'Shared groceries', 'Shared kitchen'},
      FilterField.workMode: {'Hybrid'},
      FilterField.workPreferences: {
        'Quiet working environment',
        'Similar daily routines',
      },
      FilterField.pets: {'Comfortable with pets'},
      FilterField.noise: {'Low noise'},
      FilterField.privacy: {'Balanced'},
      FilterField.sharedResponsibilities: {'Cleaning', 'Groceries', 'Cooking'},
    },
  ),
  DemoProfile(
    id: 'demo-kabir',
    name: 'Kabir',
    age: 24,
    job: 'Civil Engineer',
    location: 'Indiranagar',
    budget: '₹13,500 / month',
    monthlyBudget: 13500,
    moveIn: 'From Dec 1',
    compatibility: 78,
    bio: 'Easy-going, tidy-ish, and always up for a Sunday house dinner.',
    tags: ['NO SMOKE', 'FLEXIBLE', 'OCCASIONAL GUESTS', 'OFFICE'],
    avatar: 'K',
    state: 'Karnataka',
    city: 'Bengaluru',
    locality: 'Indiranagar',
    traits: {
      FilterField.accommodation: {'A room in an existing flat'},
      FilterField.roomPreference: {'Shared room'},
      FilterField.propertyRequirements: {'Furnished', 'Parking'},
      FilterField.smoking: {'Occasionally'},
      FilterField.alcohol: {'Socially'},
      FilterField.cleaningFrequency: {'Weekly'},
      FilterField.cleaningExpectations: {'Shared living area', 'Dishes'},
      FilterField.sleepSchedule: {'Flexible'},
      FilterField.personality: {'Extroverted'},
      FilterField.socialActivities: {'Likes socializing'},
      FilterField.guestFrequency: {'Occasionally'},
      FilterField.guestPreferences: {'Comfortable with friends visiting'},
      FilterField.foodPreferences: {'Non-vegetarian'},
      FilterField.cooking: {'Orders food frequently'},
      FilterField.kitchenExpectations: {'Separate groceries'},
      FilterField.workMode: {'Office'},
      FilterField.workPreferences: {'Similar daily routines'},
      FilterField.pets: {'Prefers no pets'},
      FilterField.noise: {'Moderate noise'},
      FilterField.privacy: {'Comfortable socializing'},
      FilterField.sharedResponsibilities: {'Dishes', 'Bills'},
    },
  ),
];
