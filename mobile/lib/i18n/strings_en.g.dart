///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsEn extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsEn _root = this; // ignore: unused_field

	@override 
	TranslationsEn $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEn(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$common$en common = _Translations$common$en._(_root);
	@override late final _Translations$shell$en shell = _Translations$shell$en._(_root);
	@override late final _Translations$onboarding$en onboarding = _Translations$onboarding$en._(_root);
	@override late final _Translations$plan$en plan = _Translations$plan$en._(_root);
	@override late final _Translations$routeMap$en routeMap = _Translations$routeMap$en._(_root);
	@override late final _Translations$location$en location = _Translations$location$en._(_root);
	@override late final _Translations$profile$en profile = _Translations$profile$en._(_root);
	@override late final _Translations$trips$en trips = _Translations$trips$en._(_root);
	@override late final _Translations$explore$en explore = _Translations$explore$en._(_root);
	@override late final _Translations$splash$en splash = _Translations$splash$en._(_root);
	@override late final _Translations$auth$en auth = _Translations$auth$en._(_root);
}

// Path: common
class _Translations$common$en extends Translations$common$tr {
	_Translations$common$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get brand => 'NavGo';
	@override String get cancel => 'Cancel';
	@override String get save => 'Save';
	@override String get continueAction => 'Continue';
	@override String get ok => 'OK';
	@override String get retry => 'Try again';
	@override String get back => 'Back';
	@override String get emDash => '—';
	@override String get defaultTravelerName => 'Traveler';
	@override late final _Translations$common$tempo$en tempo = _Translations$common$tempo$en._(_root);
	@override late final _Translations$common$group$en group = _Translations$common$group$en._(_root);
	@override late final _Translations$common$transport$en transport = _Translations$common$transport$en._(_root);
	@override late final _Translations$common$interest$en interest = _Translations$common$interest$en._(_root);
}

// Path: shell
class _Translations$shell$en extends Translations$shell$tr {
	_Translations$shell$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tabPlan => 'Plan';
	@override String get tabTrips => 'Trips';
	@override String get tabExplore => 'Explore';
	@override String get tabProfile => 'Profile';
}

// Path: onboarding
class _Translations$onboarding$en extends Translations$onboarding$tr {
	_Translations$onboarding$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String stepProgress({required Object current, required Object total}) => '${current}/${total}';
	@override String get continueAction => 'Continue';
	@override String get enterApp => 'Enter NavGo';
	@override String get resolvingLocation => 'Getting location…';
	@override String get cityRequiredSnack => 'City or district is required';
	@override late final _Translations$onboarding$welcome$en welcome = _Translations$onboarding$welcome$en._(_root);
	@override late final _Translations$onboarding$name$en name = _Translations$onboarding$name$en._(_root);
	@override late final _Translations$onboarding$tempo$en tempo = _Translations$onboarding$tempo$en._(_root);
	@override late final _Translations$onboarding$interests$en interests = _Translations$onboarding$interests$en._(_root);
	@override late final _Translations$onboarding$group$en group = _Translations$onboarding$group$en._(_root);
	@override late final _Translations$onboarding$transport$en transport = _Translations$onboarding$transport$en._(_root);
}

// Path: plan
class _Translations$plan$en extends Translations$plan$tr {
	_Translations$plan$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get selectLocation => 'Select location';
	@override String get quickStart => 'Routes for you';
	@override String get quickStartNeedLocation => 'Pick a location, then open a route suggestion.';
	@override String get quickStartBody => 'Pick a mood, preview the stops, then build your day.';
	@override String get sectionRecent => 'Recently visited';
	@override String get sectionYours => 'Your routes';
	@override String get sectionCommunity => 'Community highlights';
	@override String get sectionEmpty => 'Nothing yet';
	@override String get defaultPlanTitle => 'Day plan';
	@override String routeSummary({required Object km, required Object mins, required Object provider}) => '${km} km · ~${mins} min · ${provider}';
	@override String get greetingMorning => 'Good morning';
	@override String get greetingAfternoon => 'Good afternoon';
	@override String get greetingEvening => 'Good evening';
	@override String greetingLine({required Object greeting}) => '${greeting},';
	@override String get heroBadge => 'Today';
	@override String get heroTitle => 'One day. Real places.';
	@override String get heroBody => 'Pick a ready route or build your own — stops come from real venues.';
	@override String get heroCta => 'Plan a new day';
	@override String get errorTitle => 'Couldn’t create the plan';
	@override String get tipBanner => 'Prefer cooler hours for walking — shade and short breaks help in the afternoon.';
	@override String get openInGoogleMaps => 'Open in Google Maps';
	@override String get backToHome => 'Back to home';
	@override String get statusSigningIn => 'Signing in…';
	@override String get statusParsingIntent => 'Parsing intent with LLM…';
	@override String get statusSearchingPlaces => 'Searching places…';
	@override String get statusSearchingPlacesTemplate => 'Searching places with template…';
	@override String get statusPickingStops => 'Picking stops with LLM…';
	@override String get statusBuildingRoute => 'Building route…';
	@override String get statusReady => 'Plan ready';
	@override String get errorDestinationRequired => 'Destination is required';
	@override String get errorTimeout => 'The request timed out. Check your connection and try again.';
	@override String get errorConnection => 'Couldn’t reach the server. Make sure the API is running.';
	@override String get errorAuth => 'Couldn’t sign in. Please try again.';
	@override String get errorUnprocessable => 'Those places don’t work for a route. Try another route type.';
	@override String get errorServer => 'A server error occurred. Try again shortly.';
	@override String get errorNotEnoughPlaces => 'Not enough places found in this area. Try another destination or route type.';
	@override String get errorGeneric => 'Couldn’t create the plan. Please try again.';
	@override late final _Translations$plan$startSheet$en startSheet = _Translations$plan$startSheet$en._(_root);
	@override late final _Translations$plan$chat$en chat = _Translations$plan$chat$en._(_root);
	@override late final _Translations$plan$suggestion$en suggestion = _Translations$plan$suggestion$en._(_root);
	@override String get suggestionsLoading => 'Preparing routes…';
	@override late final _Translations$plan$preview$en preview = _Translations$plan$preview$en._(_root);
	@override late final _Translations$plan$routelistFallback$en routelistFallback = _Translations$plan$routelistFallback$en._(_root);
}

// Path: routeMap
class _Translations$routeMap$en extends Translations$routeMap$tr {
	_Translations$routeMap$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get openRoute => 'Start route';
	@override String get endRoute => 'End';
	@override String get youAreHere => 'You are here';
	@override String get currentStop => 'Next stop';
	@override String get currentDestination => 'Current destination';
	@override String get completed => 'Completed';
	@override String get inProgress => 'In progress';
	@override String get notStarted => 'Not started';
	@override String stopsRemaining({required Object count, required Object status}) => '${count} stops left · ${status}';
	@override String arrived({required Object name}) => 'You arrived at ${name}';
	@override String get locationError => 'Couldn’t get location. Route map can’t start.';
	@override String get routeError => 'Couldn’t draw the route. Try another travel mode.';
	@override String get transitHint => 'Public transit';
	@override String get transitEmpty => 'No bus or transit line for this stretch. Walking is better.';
	@override String transitWalkTo({required Object stop}) => 'Walk to ${stop}';
	@override String transitRide({required Object line, required Object from, required Object to}) => '${line} · ${from} → ${to}';
	@override String get transitWalkDest => 'Get off, walk to destination';
	@override String get transitBoard => 'Boarding stop';
	@override String get modeWalk => 'Walk';
	@override String get modeTransit => 'Transit';
	@override String get modeDrive => 'Drive';
	@override String get modeBike => 'Bike';
}

// Path: location
class _Translations$location$en extends Translations$location$tr {
	_Translations$location$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get requiredTitle => 'Location required';
	@override String get failedTitle => 'Couldn’t get location';
	@override String get manualTitle => 'City or district';
	@override String get manualHint => 'e.g. Antalya, Muratpaşa';
	@override String get enterManually => 'Enter manually';
	@override String get openSettings => 'Open settings';
	@override late final _Translations$location$settingsRequired$en settingsRequired = _Translations$location$settingsRequired$en._(_root);
	@override String get retryMessage => 'Couldn’t get location. You can try again or type the city.';
	@override late final _Translations$location$manualEntry$en manualEntry = _Translations$location$manualEntry$en._(_root);
}

// Path: profile
class _Translations$profile$en extends Translations$profile$tr {
	_Translations$profile$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Profile';
	@override String get noLocation => 'No location';
	@override String get sectionTravelProfile => 'Travel profile';
	@override String get sectionAccount => 'Account settings';
	@override String get sectionApp => 'App settings';
	@override String get labelLocation => 'Location';
	@override String get labelTempo => 'Tempo';
	@override String get labelInterests => 'Interests';
	@override String get labelGroup => 'Group';
	@override String get labelTransport => 'Transport';
	@override String get labelLanguage => 'Language';
	@override String get labelEmail => 'Email';
	@override String get changePassword => 'Change password';
	@override String get currentPassword => 'Current password';
	@override String get newPassword => 'New password';
	@override String get confirmPassword => 'Confirm password';
	@override String get changePasswordCta => 'Update';
	@override String get passwordChanged => 'Password updated';
	@override String get passwordMismatch => 'Passwords do not match';
	@override String get passwordWrong => 'Current password is incorrect';
	@override String get passwordMin => 'Password must be at least 8 characters';
	@override String get noEmail => '—';
	@override String get logout => 'Sign out';
	@override String get logoutConfirmTitle => 'Do you want to sign out?';
	@override String get logoutConfirmYes => 'Yes';
	@override String get logoutConfirmNo => 'No';
}

// Path: trips
class _Translations$trips$en extends Translations$trips$tr {
	_Translations$trips$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Trips';
	@override String get subtitle => 'Routes you created and favorited.';
	@override String get emptyTitle => 'No routes yet';
	@override String get emptyBody => 'Create a route or favorite a plan.';
	@override String get tabOwned => 'My routes';
	@override String get tabFavorites => 'Favorites';
	@override String get newRoute => 'New route';
	@override String get titleLabel => 'Title';
	@override String get areaLabel => 'Area';
	@override String get addStopHint => 'Search stop…';
	@override String get detailTitle => 'Route';
	@override String get stops => 'Stops';
	@override String get publicToggle => 'Public';
	@override String get publicHint => 'Visible in Explore and shareable.';
	@override String get privateHint => 'Only you can see it.';
	@override String get publicBadge => 'Public';
	@override String get privateBadge => 'Private';
	@override String get communityBadge => 'Community';
	@override String get readOnlyHint => 'This route is shared with the community. You can travel it; only the owner can edit.';
	@override String get likes => 'Likes';
	@override String get comments => 'Comments';
	@override String get commentHint => 'Write a comment…';
	@override String get linkCopied => 'Share link copied';
	@override String get loadError => 'Could not load route';
	@override String get noArea => 'No area';
	@override String get noPlacesFound => 'No places found';
	@override String get saveToTrips => 'Save to Trips';
	@override String get saved => 'Saved to Trips';
	@override String get favorite => 'Favorite';
	@override String get unfavorite => 'Remove favorite';
	@override String get createTitle => 'New route';
	@override String get searchPlaces => 'Search places…';
	@override String get bestMatch => 'Best match';
	@override String get suggestedPlaces => 'Suggested places';
	@override String get addStop => '+ Add Stop';
	@override String get stopsHint => 'Drag to reorder or swipe left to delete. Tap the map to drop a stop pin.';
	@override String get addNewStop => 'Add new stop';
	@override String get saveRoute => 'Save route';
	@override String get minStops => 'Add at least 1 stop';
	@override String get alreadyAdded => 'Stop already added';
	@override String get titleHint => 'Route title';
	@override String get titleRequired => 'Route title is required';
	@override String get deleteStop => 'Delete';
	@override String get nearbyPlaces => 'Nearby places';
	@override String get mapPickLoading => 'Adding location…';
	@override String get mapPinFailed => 'No place found near this point';
	@override String get myLocation => 'Go to my location';
	@override String get locateFailed => 'Could not get location';
}

// Path: explore
class _Translations$explore$en extends Translations$explore$tr {
	_Translations$explore$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Explore';
	@override String get subtitle => 'Routes shared by the community.';
	@override String get empty => 'No routes in this mode yet.';
	@override String get modeTop => 'Top';
	@override String get modeHot => 'Hot';
	@override String get modeForYou => 'For you';
	@override String get modeNearby => 'Nearby';
	@override String get modeAll => 'All';
	@override String get likes => 'likes';
	@override String get comments => 'comments';
}

// Path: splash
class _Translations$splash$en extends Translations$splash$tr {
	_Translations$splash$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tagline => 'Grounded day plans';
	@override String get continueAction => 'Continue';
}

// Path: auth
class _Translations$auth$en extends Translations$auth$tr {
	_Translations$auth$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tabLogin => 'Sign in';
	@override String get tabRegister => 'Register';
	@override String get loginSubtitle => 'Continue with your account — plans stay tied to you.';
	@override String get registerSubtitle => 'Create an account — sign in with email and password.';
	@override String get emailLabel => 'Email';
	@override String get emailHint => 'you@email.com';
	@override String get passwordLabel => 'Password';
	@override String get passwordHintRegister => 'At least 8 characters';
	@override String get firstNameLabel => 'First name';
	@override String get lastNameLabel => 'Last name';
	@override String get loginCta => 'Sign in';
	@override String get registerCta => 'Create account';
	@override String get errorEmail => 'Enter a valid email';
	@override String get errorPasswordMin => 'Password must be at least 8 characters';
	@override String get errorPasswordRequired => 'Password is required';
	@override String get errorFirstName => 'First name is required';
	@override String get errorLastName => 'Last name is required';
	@override String get errorInvalidCredentials => 'Incorrect email or password';
	@override String get errorEmailTaken => 'This email is already registered — try signing in';
	@override String get errorValidation => 'Check your details and try again';
	@override String get errorConnection => 'Couldn’t reach the server. Check your connection.';
	@override String get errorGeneric => 'Something went wrong. Please try again.';
}

// Path: common.tempo
class _Translations$common$tempo$en extends Translations$common$tempo$tr {
	_Translations$common$tempo$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get calm => 'Calm';
	@override String get balanced => 'Balanced';
	@override String get packed => 'Packed';
}

// Path: common.group
class _Translations$common$group$en extends Translations$common$group$tr {
	_Translations$common$group$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get solo => 'Solo';
	@override String get couple => 'Couple';
	@override String get friends => 'Friends';
	@override String get family => 'Family';
}

// Path: common.transport
class _Translations$common$transport$en extends Translations$common$transport$tr {
	_Translations$common$transport$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get walk => 'Walk';
	@override String get transit => 'Transit';
	@override String get drive => 'Drive';
	@override String get bike => 'Bike';
}

// Path: common.interest
class _Translations$common$interest$en extends Translations$common$interest$tr {
	_Translations$common$interest$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get history => 'History';
	@override String get food => 'Food';
	@override String get nature => 'Nature';
	@override String get art => 'Art';
	@override String get shopping => 'Shopping';
}

// Path: onboarding.welcome
class _Translations$onboarding$welcome$en extends Translations$onboarding$welcome$tr {
	_Translations$onboarding$welcome$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Plan the day with real places';
	@override String get body => 'NavGo uses your location and preferences to build a day plan from real venues.';
}

// Path: onboarding.name
class _Translations$onboarding$name$en extends Translations$onboarding$name$tr {
	_Translations$onboarding$name$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'What should we call you?';
	@override String get body => 'A short name for your profile is enough.';
	@override String get hint => 'Your name';
	@override String get errorRequired => 'We need a name so we know how to address you';
}

// Path: onboarding.tempo
class _Translations$onboarding$tempo$en extends Translations$onboarding$tempo$tr {
	_Translations$onboarding$tempo$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Day tempo';
	@override String get body => 'How many stops you want — independent of venue density.';
	@override String get calmSubtitle => 'Fewer stops · more breathing room';
	@override String get balancedSubtitle => 'Enjoy the day at ease';
	@override String get packedSubtitle => 'Explore as much as you can';
}

// Path: onboarding.interests
class _Translations$onboarding$interests$en extends Translations$onboarding$interests$tr {
	_Translations$onboarding$interests$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Your interests';
	@override String get body => 'Pick one or more. We’ll bias place search accordingly.';
	@override String get errorMinOne => 'Select at least one interest so we can suggest fitting places';
}

// Path: onboarding.group
class _Translations$onboarding$group$en extends Translations$onboarding$group$tr {
	_Translations$onboarding$group$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Who are you with?';
	@override String get body => 'Your choice shapes the route and stops.';
	@override String get soloSubtitle => 'Explore at your own pace';
	@override String get coupleSubtitle => 'Routes for two';
	@override String get friendsSubtitle => 'Shareable stops';
	@override String get familySubtitle => 'Family-friendly; no bar/pub picks';
}

// Path: onboarding.transport
class _Translations$onboarding$transport$en extends Translations$onboarding$transport$tr {
	_Translations$onboarding$transport$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'How will you get around?';
	@override String get body => 'Choose how you’ll move through the day — the route follows.';
	@override String get walkSubtitle => 'On foot';
	@override String get transitSubtitle => 'Metro · bus · tram';
	@override String get driveSubtitle => 'By car';
	@override String get bikeSubtitle => 'Easy pace';
}

// Path: plan.startSheet
class _Translations$plan$startSheet$en extends Translations$plan$startSheet$tr {
	_Translations$plan$startSheet$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Where to?';
	@override String get body => 'Use the area from your location or type another destination.';
	@override String get destinationLabel => 'Destination';
	@override String get destinationHint => 'e.g. Kadıköy, Istanbul';
	@override String get useMyLocation => 'Use my location';
	@override String get resolvingLocation => 'Getting location…';
	@override String get openInChat => 'Open in chat';
	@override String get areaRequiredSnack => 'Enter a city or district first';
}

// Path: plan.chat
class _Translations$plan$chat$en extends Translations$plan$chat$tr {
	_Translations$plan$chat$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Plan with chat';
	@override String get emptyTitle => 'Describe the day';
	@override String get emptyBody => 'Tell us the city, pace, and what you want to see — no location sharing needed.';
	@override String get inputHint => 'What do you want to do today?';
	@override String get replyHint => 'How should we change this route?';
	@override String get reply => 'Reply';
	@override String get more => 'More';
	@override String get quoting => 'Replying to route';
	@override String get tapToPreview => 'Tap to preview';
	@override String get error => 'Couldn’t suggest a route. Try again.';
	@override String get errorAuth => 'The model rejected the request (LLM key). Match the Colab key in .env.';
	@override String get retry => 'Try again';
	@override String get holdToSpeak => 'Tap to speak';
	@override String get listening => 'Recording… tap again to send';
	@override String get voiceUnavailable => 'Microphone or speech recognition isn’t available.';
	@override String get voiceEmpty => 'Nothing heard. Tap the mic again.';
	@override String get replayVoice => 'Play again';
	@override late final _Translations$plan$chat$thinking$en thinking = _Translations$plan$chat$thinking$en._(_root);
}

// Path: plan.suggestion
class _Translations$plan$suggestion$en extends Translations$plan$suggestion$tr {
	_Translations$plan$suggestion$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$plan$suggestion$historicCenter$en historicCenter = _Translations$plan$suggestion$historicCenter$en._(_root);
	@override late final _Translations$plan$suggestion$waterfront$en waterfront = _Translations$plan$suggestion$waterfront$en._(_root);
	@override late final _Translations$plan$suggestion$coffeeRoute$en coffeeRoute = _Translations$plan$suggestion$coffeeRoute$en._(_root);
	@override late final _Translations$plan$suggestion$museumCulture$en museumCulture = _Translations$plan$suggestion$museumCulture$en._(_root);
	@override late final _Translations$plan$suggestion$parksLakes$en parksLakes = _Translations$plan$suggestion$parksLakes$en._(_root);
}

// Path: plan.preview
class _Translations$plan$preview$en extends Translations$plan$preview$tr {
	_Translations$plan$preview$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get buildRoute => 'Build this route';
	@override String get dismiss => 'Not now';
	@override String get planAnyway => 'Plan anyway';
	@override String get failed => 'Couldn’t load stops. Retry or plan anyway.';
	@override String get empty => 'Not enough places found for this mood.';
}

// Path: plan.routelistFallback
class _Translations$plan$routelistFallback$en extends Translations$plan$routelistFallback$tr {
	_Translations$plan$routelistFallback$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$plan$routelistFallback$firstDay$en firstDay = _Translations$plan$routelistFallback$firstDay$en._(_root);
	@override late final _Translations$plan$routelistFallback$slow$en slow = _Translations$plan$routelistFallback$slow$en._(_root);
	@override late final _Translations$plan$routelistFallback$culture$en culture = _Translations$plan$routelistFallback$culture$en._(_root);
	@override late final _Translations$plan$routelistFallback$food$en food = _Translations$plan$routelistFallback$food$en._(_root);
}

// Path: location.settingsRequired
class _Translations$location$settingsRequired$en extends Translations$location$settingsRequired$tr {
	_Translations$location$settingsRequired$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get serviceDisabled => 'NavGo needs location services on. Please turn location on in Settings.';
	@override String get permissionDenied => 'NavGo needs location permission. Please allow it.';
	@override String get permissionDeniedForever => 'NavGo needs location permission. Enable it for NavGo in Settings.';
	@override String get fallback => 'NavGo needs location permission. Turn it on in Settings.';
}

// Path: location.manualEntry
class _Translations$location$manualEntry$en extends Translations$location$manualEntry$tr {
	_Translations$location$manualEntry$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get timeout => 'Couldn’t get location. You can continue by typing a city or district.';
	@override String get geocodeFailed => 'Got your coordinates but couldn’t resolve the address (network issue?). Type a city or district to continue.';
	@override String get unknown => 'Couldn’t resolve location due to a connection issue. Type a city or district to continue.';
	@override String get noPermission => 'You can still continue by typing a city or district without location permission.';
	@override String get fallback => 'Couldn’t resolve location. Type a city or district to continue.';
}

// Path: plan.chat.thinking
class _Translations$plan$chat$thinking$en extends Translations$plan$chat$thinking$tr {
	_Translations$plan$chat$thinking$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get s1 => 'Thinking…';
	@override String get s2 => 'Picking a mood…';
	@override String get s3 => 'Shaping the route…';
	@override String get s4 => 'Keeping the stops simple…';
	@override String get s5 => 'Checking it fits the place…';
}

// Path: plan.suggestion.historicCenter
class _Translations$plan$suggestion$historicCenter$en extends Translations$plan$suggestion$historicCenter$tr {
	_Translations$plan$suggestion$historicCenter$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Historic center';
	@override String get subtitle => 'Old streets · square · coffee';
}

// Path: plan.suggestion.waterfront
class _Translations$plan$suggestion$waterfront$en extends Translations$plan$suggestion$waterfront$tr {
	_Translations$plan$suggestion$waterfront$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Waterfront / harbor';
	@override String get subtitle => 'By the water · walk · views';
}

// Path: plan.suggestion.coffeeRoute
class _Translations$plan$suggestion$coffeeRoute$en extends Translations$plan$suggestion$coffeeRoute$tr {
	_Translations$plan$suggestion$coffeeRoute$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Coffee route';
	@override String get subtitle => 'Three stops · calm pace';
}

// Path: plan.suggestion.museumCulture
class _Translations$plan$suggestion$museumCulture$en extends Translations$plan$suggestion$museumCulture$tr {
	_Translations$plan$suggestion$museumCulture$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Museum & culture';
	@override String get subtitle => 'Museum · gallery · monument';
}

// Path: plan.suggestion.parksLakes
class _Translations$plan$suggestion$parksLakes$en extends Translations$plan$suggestion$parksLakes$tr {
	_Translations$plan$suggestion$parksLakes$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Parks & lakes';
	@override String get subtitle => 'Green space · walk · unwind';
}

// Path: plan.routelistFallback.firstDay
class _Translations$plan$routelistFallback$firstDay$en extends Translations$plan$routelistFallback$firstDay$tr {
	_Translations$plan$routelistFallback$firstDay$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'New in town?';
	@override String get subtitle => 'A fast loop of the iconic stops';
}

// Path: plan.routelistFallback.slow
class _Translations$plan$routelistFallback$slow$en extends Translations$plan$routelistFallback$slow$tr {
	_Translations$plan$routelistFallback$slow$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Take it slow';
	@override String get subtitle => 'Coffee, a park, and a short walk';
}

// Path: plan.routelistFallback.culture
class _Translations$plan$routelistFallback$culture$en extends Translations$plan$routelistFallback$culture$tr {
	_Translations$plan$routelistFallback$culture$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Hear the story';
	@override String get subtitle => 'Museums, monuments, old streets';
}

// Path: plan.routelistFallback.food
class _Translations$plan$routelistFallback$food$en extends Translations$plan$routelistFallback$food$tr {
	_Translations$plan$routelistFallback$food$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Taste the city';
	@override String get subtitle => 'Local shops, markets, street food';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'common.brand' => 'NavGo',
			'common.cancel' => 'Cancel',
			'common.save' => 'Save',
			'common.continueAction' => 'Continue',
			'common.ok' => 'OK',
			'common.retry' => 'Try again',
			'common.back' => 'Back',
			'common.emDash' => '—',
			'common.defaultTravelerName' => 'Traveler',
			'common.tempo.calm' => 'Calm',
			'common.tempo.balanced' => 'Balanced',
			'common.tempo.packed' => 'Packed',
			'common.group.solo' => 'Solo',
			'common.group.couple' => 'Couple',
			'common.group.friends' => 'Friends',
			'common.group.family' => 'Family',
			'common.transport.walk' => 'Walk',
			'common.transport.transit' => 'Transit',
			'common.transport.drive' => 'Drive',
			'common.transport.bike' => 'Bike',
			'common.interest.history' => 'History',
			'common.interest.food' => 'Food',
			'common.interest.nature' => 'Nature',
			'common.interest.art' => 'Art',
			'common.interest.shopping' => 'Shopping',
			'shell.tabPlan' => 'Plan',
			'shell.tabTrips' => 'Trips',
			'shell.tabExplore' => 'Explore',
			'shell.tabProfile' => 'Profile',
			'onboarding.stepProgress' => ({required Object current, required Object total}) => '${current}/${total}',
			'onboarding.continueAction' => 'Continue',
			'onboarding.enterApp' => 'Enter NavGo',
			'onboarding.resolvingLocation' => 'Getting location…',
			'onboarding.cityRequiredSnack' => 'City or district is required',
			'onboarding.welcome.title' => 'Plan the day with real places',
			'onboarding.welcome.body' => 'NavGo uses your location and preferences to build a day plan from real venues.',
			'onboarding.name.title' => 'What should we call you?',
			'onboarding.name.body' => 'A short name for your profile is enough.',
			'onboarding.name.hint' => 'Your name',
			'onboarding.name.errorRequired' => 'We need a name so we know how to address you',
			'onboarding.tempo.title' => 'Day tempo',
			'onboarding.tempo.body' => 'How many stops you want — independent of venue density.',
			'onboarding.tempo.calmSubtitle' => 'Fewer stops · more breathing room',
			'onboarding.tempo.balancedSubtitle' => 'Enjoy the day at ease',
			'onboarding.tempo.packedSubtitle' => 'Explore as much as you can',
			'onboarding.interests.title' => 'Your interests',
			'onboarding.interests.body' => 'Pick one or more. We’ll bias place search accordingly.',
			'onboarding.interests.errorMinOne' => 'Select at least one interest so we can suggest fitting places',
			'onboarding.group.title' => 'Who are you with?',
			'onboarding.group.body' => 'Your choice shapes the route and stops.',
			'onboarding.group.soloSubtitle' => 'Explore at your own pace',
			'onboarding.group.coupleSubtitle' => 'Routes for two',
			'onboarding.group.friendsSubtitle' => 'Shareable stops',
			'onboarding.group.familySubtitle' => 'Family-friendly; no bar/pub picks',
			'onboarding.transport.title' => 'How will you get around?',
			'onboarding.transport.body' => 'Choose how you’ll move through the day — the route follows.',
			'onboarding.transport.walkSubtitle' => 'On foot',
			'onboarding.transport.transitSubtitle' => 'Metro · bus · tram',
			'onboarding.transport.driveSubtitle' => 'By car',
			'onboarding.transport.bikeSubtitle' => 'Easy pace',
			'plan.selectLocation' => 'Select location',
			'plan.quickStart' => 'Routes for you',
			'plan.quickStartNeedLocation' => 'Pick a location, then open a route suggestion.',
			'plan.quickStartBody' => 'Pick a mood, preview the stops, then build your day.',
			'plan.sectionRecent' => 'Recently visited',
			'plan.sectionYours' => 'Your routes',
			'plan.sectionCommunity' => 'Community highlights',
			'plan.sectionEmpty' => 'Nothing yet',
			'plan.defaultPlanTitle' => 'Day plan',
			'plan.routeSummary' => ({required Object km, required Object mins, required Object provider}) => '${km} km · ~${mins} min · ${provider}',
			'plan.greetingMorning' => 'Good morning',
			'plan.greetingAfternoon' => 'Good afternoon',
			'plan.greetingEvening' => 'Good evening',
			'plan.greetingLine' => ({required Object greeting}) => '${greeting},',
			'plan.heroBadge' => 'Today',
			'plan.heroTitle' => 'One day. Real places.',
			'plan.heroBody' => 'Pick a ready route or build your own — stops come from real venues.',
			'plan.heroCta' => 'Plan a new day',
			'plan.errorTitle' => 'Couldn’t create the plan',
			'plan.tipBanner' => 'Prefer cooler hours for walking — shade and short breaks help in the afternoon.',
			'plan.openInGoogleMaps' => 'Open in Google Maps',
			'plan.backToHome' => 'Back to home',
			'plan.statusSigningIn' => 'Signing in…',
			'plan.statusParsingIntent' => 'Parsing intent with LLM…',
			'plan.statusSearchingPlaces' => 'Searching places…',
			'plan.statusSearchingPlacesTemplate' => 'Searching places with template…',
			'plan.statusPickingStops' => 'Picking stops with LLM…',
			'plan.statusBuildingRoute' => 'Building route…',
			'plan.statusReady' => 'Plan ready',
			'plan.errorDestinationRequired' => 'Destination is required',
			'plan.errorTimeout' => 'The request timed out. Check your connection and try again.',
			'plan.errorConnection' => 'Couldn’t reach the server. Make sure the API is running.',
			'plan.errorAuth' => 'Couldn’t sign in. Please try again.',
			'plan.errorUnprocessable' => 'Those places don’t work for a route. Try another route type.',
			'plan.errorServer' => 'A server error occurred. Try again shortly.',
			'plan.errorNotEnoughPlaces' => 'Not enough places found in this area. Try another destination or route type.',
			'plan.errorGeneric' => 'Couldn’t create the plan. Please try again.',
			'plan.startSheet.title' => 'Where to?',
			'plan.startSheet.body' => 'Use the area from your location or type another destination.',
			'plan.startSheet.destinationLabel' => 'Destination',
			'plan.startSheet.destinationHint' => 'e.g. Kadıköy, Istanbul',
			'plan.startSheet.useMyLocation' => 'Use my location',
			'plan.startSheet.resolvingLocation' => 'Getting location…',
			'plan.startSheet.openInChat' => 'Open in chat',
			'plan.startSheet.areaRequiredSnack' => 'Enter a city or district first',
			'plan.chat.title' => 'Plan with chat',
			'plan.chat.emptyTitle' => 'Describe the day',
			'plan.chat.emptyBody' => 'Tell us the city, pace, and what you want to see — no location sharing needed.',
			'plan.chat.inputHint' => 'What do you want to do today?',
			'plan.chat.replyHint' => 'How should we change this route?',
			'plan.chat.reply' => 'Reply',
			'plan.chat.more' => 'More',
			'plan.chat.quoting' => 'Replying to route',
			'plan.chat.tapToPreview' => 'Tap to preview',
			'plan.chat.error' => 'Couldn’t suggest a route. Try again.',
			'plan.chat.errorAuth' => 'The model rejected the request (LLM key). Match the Colab key in .env.',
			'plan.chat.retry' => 'Try again',
			'plan.chat.holdToSpeak' => 'Tap to speak',
			'plan.chat.listening' => 'Recording… tap again to send',
			'plan.chat.voiceUnavailable' => 'Microphone or speech recognition isn’t available.',
			'plan.chat.voiceEmpty' => 'Nothing heard. Tap the mic again.',
			'plan.chat.replayVoice' => 'Play again',
			'plan.chat.thinking.s1' => 'Thinking…',
			'plan.chat.thinking.s2' => 'Picking a mood…',
			'plan.chat.thinking.s3' => 'Shaping the route…',
			'plan.chat.thinking.s4' => 'Keeping the stops simple…',
			'plan.chat.thinking.s5' => 'Checking it fits the place…',
			'plan.suggestion.historicCenter.title' => 'Historic center',
			'plan.suggestion.historicCenter.subtitle' => 'Old streets · square · coffee',
			'plan.suggestion.waterfront.title' => 'Waterfront / harbor',
			'plan.suggestion.waterfront.subtitle' => 'By the water · walk · views',
			'plan.suggestion.coffeeRoute.title' => 'Coffee route',
			'plan.suggestion.coffeeRoute.subtitle' => 'Three stops · calm pace',
			'plan.suggestion.museumCulture.title' => 'Museum & culture',
			'plan.suggestion.museumCulture.subtitle' => 'Museum · gallery · monument',
			'plan.suggestion.parksLakes.title' => 'Parks & lakes',
			'plan.suggestion.parksLakes.subtitle' => 'Green space · walk · unwind',
			'plan.suggestionsLoading' => 'Preparing routes…',
			'plan.preview.buildRoute' => 'Build this route',
			'plan.preview.dismiss' => 'Not now',
			'plan.preview.planAnyway' => 'Plan anyway',
			'plan.preview.failed' => 'Couldn’t load stops. Retry or plan anyway.',
			'plan.preview.empty' => 'Not enough places found for this mood.',
			'plan.routelistFallback.firstDay.title' => 'New in town?',
			'plan.routelistFallback.firstDay.subtitle' => 'A fast loop of the iconic stops',
			'plan.routelistFallback.slow.title' => 'Take it slow',
			'plan.routelistFallback.slow.subtitle' => 'Coffee, a park, and a short walk',
			'plan.routelistFallback.culture.title' => 'Hear the story',
			'plan.routelistFallback.culture.subtitle' => 'Museums, monuments, old streets',
			'plan.routelistFallback.food.title' => 'Taste the city',
			'plan.routelistFallback.food.subtitle' => 'Local shops, markets, street food',
			'routeMap.openRoute' => 'Start route',
			'routeMap.endRoute' => 'End',
			'routeMap.youAreHere' => 'You are here',
			'routeMap.currentStop' => 'Next stop',
			'routeMap.currentDestination' => 'Current destination',
			'routeMap.completed' => 'Completed',
			'routeMap.inProgress' => 'In progress',
			'routeMap.notStarted' => 'Not started',
			'routeMap.stopsRemaining' => ({required Object count, required Object status}) => '${count} stops left · ${status}',
			'routeMap.arrived' => ({required Object name}) => 'You arrived at ${name}',
			'routeMap.locationError' => 'Couldn’t get location. Route map can’t start.',
			'routeMap.routeError' => 'Couldn’t draw the route. Try another travel mode.',
			'routeMap.transitHint' => 'Public transit',
			'routeMap.transitEmpty' => 'No bus or transit line for this stretch. Walking is better.',
			'routeMap.transitWalkTo' => ({required Object stop}) => 'Walk to ${stop}',
			'routeMap.transitRide' => ({required Object line, required Object from, required Object to}) => '${line} · ${from} → ${to}',
			'routeMap.transitWalkDest' => 'Get off, walk to destination',
			'routeMap.transitBoard' => 'Boarding stop',
			'routeMap.modeWalk' => 'Walk',
			'routeMap.modeTransit' => 'Transit',
			'routeMap.modeDrive' => 'Drive',
			'routeMap.modeBike' => 'Bike',
			'location.requiredTitle' => 'Location required',
			'location.failedTitle' => 'Couldn’t get location',
			'location.manualTitle' => 'City or district',
			'location.manualHint' => 'e.g. Antalya, Muratpaşa',
			'location.enterManually' => 'Enter manually',
			'location.openSettings' => 'Open settings',
			'location.settingsRequired.serviceDisabled' => 'NavGo needs location services on. Please turn location on in Settings.',
			'location.settingsRequired.permissionDenied' => 'NavGo needs location permission. Please allow it.',
			'location.settingsRequired.permissionDeniedForever' => 'NavGo needs location permission. Enable it for NavGo in Settings.',
			'location.settingsRequired.fallback' => 'NavGo needs location permission. Turn it on in Settings.',
			'location.retryMessage' => 'Couldn’t get location. You can try again or type the city.',
			'location.manualEntry.timeout' => 'Couldn’t get location. You can continue by typing a city or district.',
			'location.manualEntry.geocodeFailed' => 'Got your coordinates but couldn’t resolve the address (network issue?). Type a city or district to continue.',
			'location.manualEntry.unknown' => 'Couldn’t resolve location due to a connection issue. Type a city or district to continue.',
			'location.manualEntry.noPermission' => 'You can still continue by typing a city or district without location permission.',
			'location.manualEntry.fallback' => 'Couldn’t resolve location. Type a city or district to continue.',
			'profile.title' => 'Profile',
			'profile.noLocation' => 'No location',
			'profile.sectionTravelProfile' => 'Travel profile',
			'profile.sectionAccount' => 'Account settings',
			'profile.sectionApp' => 'App settings',
			'profile.labelLocation' => 'Location',
			'profile.labelTempo' => 'Tempo',
			'profile.labelInterests' => 'Interests',
			'profile.labelGroup' => 'Group',
			'profile.labelTransport' => 'Transport',
			'profile.labelLanguage' => 'Language',
			'profile.labelEmail' => 'Email',
			'profile.changePassword' => 'Change password',
			'profile.currentPassword' => 'Current password',
			'profile.newPassword' => 'New password',
			'profile.confirmPassword' => 'Confirm password',
			'profile.changePasswordCta' => 'Update',
			'profile.passwordChanged' => 'Password updated',
			'profile.passwordMismatch' => 'Passwords do not match',
			'profile.passwordWrong' => 'Current password is incorrect',
			'profile.passwordMin' => 'Password must be at least 8 characters',
			'profile.noEmail' => '—',
			'profile.logout' => 'Sign out',
			'profile.logoutConfirmTitle' => 'Do you want to sign out?',
			'profile.logoutConfirmYes' => 'Yes',
			'profile.logoutConfirmNo' => 'No',
			'trips.title' => 'Trips',
			'trips.subtitle' => 'Routes you created and favorited.',
			'trips.emptyTitle' => 'No routes yet',
			'trips.emptyBody' => 'Create a route or favorite a plan.',
			'trips.tabOwned' => 'My routes',
			'trips.tabFavorites' => 'Favorites',
			'trips.newRoute' => 'New route',
			'trips.titleLabel' => 'Title',
			'trips.areaLabel' => 'Area',
			'trips.addStopHint' => 'Search stop…',
			'trips.detailTitle' => 'Route',
			'trips.stops' => 'Stops',
			'trips.publicToggle' => 'Public',
			'trips.publicHint' => 'Visible in Explore and shareable.',
			'trips.privateHint' => 'Only you can see it.',
			'trips.publicBadge' => 'Public',
			'trips.privateBadge' => 'Private',
			'trips.communityBadge' => 'Community',
			'trips.readOnlyHint' => 'This route is shared with the community. You can travel it; only the owner can edit.',
			'trips.likes' => 'Likes',
			'trips.comments' => 'Comments',
			'trips.commentHint' => 'Write a comment…',
			'trips.linkCopied' => 'Share link copied',
			'trips.loadError' => 'Could not load route',
			'trips.noArea' => 'No area',
			'trips.noPlacesFound' => 'No places found',
			'trips.saveToTrips' => 'Save to Trips',
			'trips.saved' => 'Saved to Trips',
			'trips.favorite' => 'Favorite',
			'trips.unfavorite' => 'Remove favorite',
			'trips.createTitle' => 'New route',
			'trips.searchPlaces' => 'Search places…',
			'trips.bestMatch' => 'Best match',
			'trips.suggestedPlaces' => 'Suggested places',
			'trips.addStop' => '+ Add Stop',
			'trips.stopsHint' => 'Drag to reorder or swipe left to delete. Tap the map to drop a stop pin.',
			'trips.addNewStop' => 'Add new stop',
			'trips.saveRoute' => 'Save route',
			'trips.minStops' => 'Add at least 1 stop',
			'trips.alreadyAdded' => 'Stop already added',
			'trips.titleHint' => 'Route title',
			'trips.titleRequired' => 'Route title is required',
			'trips.deleteStop' => 'Delete',
			'trips.nearbyPlaces' => 'Nearby places',
			'trips.mapPickLoading' => 'Adding location…',
			'trips.mapPinFailed' => 'No place found near this point',
			'trips.myLocation' => 'Go to my location',
			'trips.locateFailed' => 'Could not get location',
			'explore.title' => 'Explore',
			'explore.subtitle' => 'Routes shared by the community.',
			'explore.empty' => 'No routes in this mode yet.',
			'explore.modeTop' => 'Top',
			'explore.modeHot' => 'Hot',
			'explore.modeForYou' => 'For you',
			'explore.modeNearby' => 'Nearby',
			'explore.modeAll' => 'All',
			'explore.likes' => 'likes',
			'explore.comments' => 'comments',
			'splash.tagline' => 'Grounded day plans',
			'splash.continueAction' => 'Continue',
			'auth.tabLogin' => 'Sign in',
			'auth.tabRegister' => 'Register',
			'auth.loginSubtitle' => 'Continue with your account — plans stay tied to you.',
			'auth.registerSubtitle' => 'Create an account — sign in with email and password.',
			'auth.emailLabel' => 'Email',
			'auth.emailHint' => 'you@email.com',
			'auth.passwordLabel' => 'Password',
			'auth.passwordHintRegister' => 'At least 8 characters',
			'auth.firstNameLabel' => 'First name',
			'auth.lastNameLabel' => 'Last name',
			'auth.loginCta' => 'Sign in',
			'auth.registerCta' => 'Create account',
			'auth.errorEmail' => 'Enter a valid email',
			'auth.errorPasswordMin' => 'Password must be at least 8 characters',
			'auth.errorPasswordRequired' => 'Password is required',
			'auth.errorFirstName' => 'First name is required',
			'auth.errorLastName' => 'Last name is required',
			'auth.errorInvalidCredentials' => 'Incorrect email or password',
			'auth.errorEmailTaken' => 'This email is already registered — try signing in',
			'auth.errorValidation' => 'Check your details and try again',
			'auth.errorConnection' => 'Couldn’t reach the server. Check your connection.',
			'auth.errorGeneric' => 'Something went wrong. Please try again.',
			_ => null,
		};
	}
}
