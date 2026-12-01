class DemoProfile {
  const DemoProfile({
    required this.name,
    required this.age,
    required this.job,
    required this.location,
    required this.budget,
    required this.moveIn,
    required this.compatibility,
    required this.bio,
    required this.tags,
    required this.avatar,
  });

  final String name;
  final int age;
  final String job;
  final String location;
  final String budget;
  final String moveIn;
  final int compatibility;
  final String bio;
  final List<String> tags;
  final String avatar;
}

const demoProfiles = <DemoProfile>[
  DemoProfile(
    name: 'Arjun',
    age: 23,
    job: 'Software Developer',
    location: 'Chennai',
    budget: '₹12,000 / month',
    moveIn: 'Next month',
    compatibility: 89,
    bio: 'Looking for someone chill, respectful, and comfortable sharing responsibilities.',
    tags: ['NON-SMOKER', 'NIGHT OWL', 'CLEAN WEEKLY', 'WORKS FROM HOME'],
    avatar: 'A',
  ),
  DemoProfile(
    name: 'Meera',
    age: 26,
    job: 'Product Designer',
    location: 'Chennai',
    budget: '₹14,000 / month',
    moveIn: 'In 3 weeks',
    compatibility: 84,
    bio: 'Plants, playlists, and a calm home. Happy to split cooking and groceries.',
    tags: ['VEGAN', 'EARLY BIRD', 'SOCIAL', 'HYBRID'],
    avatar: 'M',
  ),
  DemoProfile(
    name: 'Kabir',
    age: 24,
    job: 'Civil Engineer',
    location: 'Indiranagar',
    budget: '₹13,500 / month',
    moveIn: 'From Dec 1',
    compatibility: 78,
    bio: 'Easy-going, tidy-ish, and always up for a Sunday house dinner.',
    tags: ['NO SMOKE', 'FLEXIBLE', 'OCCASIONAL GUESTS', 'OFFICE'],
    avatar: 'K',
  ),
];
