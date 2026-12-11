import '../../common/app_assets.dart';

class OnboardingData {
  const OnboardingData({
    required this.image,
    required this.title,
    required this.buttonLabel,
    this.description,
    this.darkPanel = true,
  });

  final String image;
  final String title;
  final String? description;
  final String buttonLabel;

  /// true: text sits on a black rounded panel, false: text over the image.
  final bool darkPanel;
}

const List<OnboardingData> kOnboardingPages = [
  OnboardingData(
    image: AppAssets.onboardingOne,
    title: 'Find Your Next\nFavorite Movie Here',
    description:
    'Get access to a huge library of movies\nto suit all tastes. You will love it.',
    buttonLabel: 'Explore Now',
    darkPanel: false,
  ),
  OnboardingData(
    image: AppAssets.onboardingTwe,
    title: 'Discover Movies',
    description:
    'Explore a vast collection of movies in all\nqualities and genres. Find your next\nfavorite film with ease.',
    buttonLabel: 'Next',
  ),
  OnboardingData(
    image: AppAssets.onboardingThree,
    title: 'Explore All Genres',
    description:
    'Discover movies from every genre, in all available qualities. Find something new and exciting to watch every day.',
    buttonLabel: 'Next',
  ),
  OnboardingData(
    image: AppAssets.onboardingFour,
    title: 'Create WatchLists',
    description:
    'Save movies to your watchList to keep track of what you want to watch next. Enjoy films in various qualities and genres.',
    buttonLabel: 'Next',
  ),
  OnboardingData(
    image: AppAssets.onboardingFive,
    title: 'Rate, Review, and Learn',
    description:
    "Share your thoughts on the movies you've watched. Dive deep into film details and help others discover great movies with your reviews.",
    buttonLabel: 'Next',
  ),
  OnboardingData(
    image: AppAssets.onboardingSix,
    title: 'Start Watching Now',
    buttonLabel: 'Finish',
  ),
];