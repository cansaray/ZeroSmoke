# ZeroSmoke Automation Tasks

- [ ] ## Prompt 32: Stepper, Glass Quote Panel, and Dynamic Background Skeleton
Phase 1: Stepper, Glass Quote Panel, and Dynamic Background Skeleton
We want to integrate the user onboarding flow in our Flutter project into our DayCycleTheme architecture, remove the neon lines on the left side, and add a smart progress indicator at the top.
Please structure the onboarding skeleton code as follows:
1. Background and Dynamic Stepper (Progress Indicator):
   * Bind the background gradients to theme.topSkyColor and theme.horizonColor based on the device's current time.
   * Add a thin, 6-segment horizontal progress bar at the very top of the page (below the SafeArea) showing the total number of steps. Active steps should be theme.accentColor, and remaining steps should be Colors.white.withValues(alpha: 0.15).
2. Modern Glass Quote Panel (Quote Card):
   * Completely remove the harsh green vertical neon light bar on the left side of the quotes.
   * Wrap the quotes inside a modern frosted glass panel (BackdropFilter blur: 10, background theme.ambientColor.withValues(alpha: 0.15), border Border.all(color: Colors.white.withValues(alpha: 0.08)), BorderRadius.circular(20)).
   * Highlight accented words within the quotes (e.g., "BRAVE", "YOU WILL SUCCEED") with theme.accentColor; make normal text theme.textPrimary.
3. Bottom Navigation and Button Integrity:
   * Prevent text overflows like "Scatter the smoke, St..."; fix the button text to "Get Started" or "Continue".
   * Make the forward button's color a gradient of theme.accentColor, keep the back arrow button, and wrap both in SafeArea(bottom: true).
Standardize this background, stepper, and quote panel while keeping the form input fields as they are for now.

- [ ] ## Prompt 33: Step Merging, Extra Data (Motivation & Crisis Hour), and Input Integration
Phase 2: Step Merging, Extra Data (Motivation & Crisis Hour), and Input Integration
Great, now we are logically merging the onboarding steps and incorporating two critical pieces of data required for our analysis engine (Main Motivation and Most Critical Crisis Hour) into the form flow.
Please transform the onboarding flow into 6 optimized steps:
1. Step Layout and Merges:
   * Step 1: Welcome & Vision (Logo + "Clear the Smoke, Discover Life" + Get Started)
   * Step 2: Name & Decision Time (First-Last Name TextField + Quit Date/Time Picker combined)
   * Step 3: Consumption Details (Two fields on the same screen: "How many per day?" and "How many in a pack?")
   * Step 4: Financial Balance Sheet (Two fields on the same screen: "Current pack price (₺)" and "How many years have you been smoking?")
   * Step 5 (NEW - Main Motivation): 4 sleek selection chips [Health | Savings | Family | Performance]
   * Step 6 (NEW - Critical Crisis Hour): [Morning Coffee | After Meal | Work Stress | Night]
2. Input Components Design:
   * Convert the background of all TextFields and date pickers to a translucent glass look (Colors.white.withValues(alpha: 0.05)).
   * When focused (focusedBorder), make their borders glow with theme.accentColor.
   * Ensure numeric keyboards (TextInputType.number) open properly and wrap the content in a SingleChildScrollView to prevent overflow when the keyboard opens.
Could you provide the final, high-performance code of the onboarding flow that transfers all this collected data to the UserPreferences/Database model and is fully compatible with DayCycleTheme?

- [ ] ## Prompt 34: Two Basic Card Skeletons (Habit & Finance) and Background
Phase 1: Two Basic Card Skeletons (Habit & Finance) and Background
We want to transform the "Quit Details Edit" screen in our Flutter project into a structure free from unnecessary vertical spacing, fully compatible with our DayCycleTheme architecture, and featuring grouped glass panels (cigarette type selection will not be added).
Please structure the form code ONLY for these first two panels:
1. Top Area Cleanup and Dynamic Background:
   * Completely delete the large logo and "Clear the Smoke..." quote box at the top.
   * Bind the page background gradients to theme.topSkyColor and theme.horizonColor based on the current time.
2. Card 1 - Habit & History (Glassmorphism Card):
   * Frosted glass panel (BackdropFilter blur: 10, background theme.ambientColor.withValues(alpha: 0.15)):
   * Quit Smoking Time (Date & Time Picker).
   * Smoked Count Per Day and Sticks Per Pack (Two compact TextFields side-by-side in the same row: Row -> Expanded).
   * How Many Years Have You Smoked? (Numeric TextField).
3. Card 2 - Financial Settings:
   * Currency Selector: 4 compact pill chips side-by-side [ ₺ | $ | € | £ ]. The active one should take theme.accentColor fill and border.
   * Current Pack Price (Numeric decimal TextField). Below it, add a note in 11 sp size and theme.textSecondary color: "💡 The updated pack price applies to savings calculations from today onwards."
   * Smoking Duration for One Cigarette (Min).
Leave the psychology/motivation card and buttons for the next step, and create only these two panels and the background code.

- [ ] ## Prompt 35: Motivation Card, Chips, and Sticky Save Button (Sticky CTA)
Phase 2: Motivation Card, Chips, and Sticky Save Button (Sticky CTA)
Great, now we are adding the Psychology & Notification Strategy area from Onboarding to the "Quit Details Edit" screen and completing the sticky save button.
Please add the following components in the code:
1. Card 3 - Psychology & Notification Strategy (Glass Panel):
   * Most Critical Crisis Hour: 4 horizontally scrolling selection chips: [Morning Coffee] [After Meal] [Work Stress] [Night Alone]
   * Main Quit Motivation: 4 selection chips: [Health] [Financial Freedom] [Family / Loved Ones] [Physical Performance & Sport]
   * Selected chips should be highlighted directly with theme.accentColor.withValues(alpha: 0.2) background and theme.accentColor border.
   * Personal Victory Note: Multi-line (maxLines: 3) TextField (hintText: Write your promise to yourself here...).
2. Sticky Save Button (Sticky Bottom CTA):
   * Take the "Save Changes" button out of the list and pin it to the very bottom inside SafeArea(bottom: true).
   * Make its width full screen and its background a gradient of theme.accentColor.
   * Wrap the form area in SingleChildScrollView(padding: EdgeInsets.only(bottom: 95)) to prevent the last input field from staying behind the button and to prevent screen overflow when the keyboard opens.
3. Database / State Synchronization:
   * Bind a function to the save button that updates all this data in UserPreferences or the current database provider and notifies the user with a SnackBar upon success.
Could you provide the final screen code containing all these areas, error-free, and working synchronously with DayCycleTheme?

- [ ] ## Prompt 36: l10n.yaml, 9-Language Supported .arb Infrastructure, and MaterialApp Integration
Phase 1: l10n.yaml, 9-Language Supported .arb Infrastructure, and MaterialApp Integration
We want to set up the official Flutter localization (flutter_localizations) infrastructure in our Flutter project and dynamically manage all texts in the app across 9 different languages.
9 Languages to Support:
   * tr (Turkish), en (English), de (German), fr (French), es (Spanish), it (Italian), ru (Russian), ja (Japanese), ar (Arabic - with RTL support).
Please implement the following configuration completely:
1. pubspec.yaml and l10n.yaml Configuration:
   * Ensure flutter_localizations and intl packages are added.
   * Create l10n.yaml in the root directory:
     arb-dir: lib/l10n
     template-arb-file: app_en.arb
     output-localization-file: app_localizations.dart
2. ARB File Skeletons (lib/l10n/):
   * Create files like app_en.arb, app_tr.arb, app_ru.arb, app_ar.arb, etc.
   * Add keys for onboarding slogans, navigation titles (Panel, Health, Statistics, Achievement), settings, quit detail labels, and error messages.
3. MaterialApp & RTL Configuration:
   * Bind delegates to the MaterialApp widget:
     localizationsDelegates: AppLocalizations.localizationsDelegates,
     supportedLocales: AppLocalizations.supportedLocales,
     locale: currentSelectedLocale, // Current Locale coming from State
   * Ensure automatic RTL (right-to-left) flow for Directionality and layouts when Arabic (ar) is selected.
Leaving the language selection screen UI for the next step, could you provide this foundational infrastructure and language provider (LocaleProvider / ChangeNotifier)?

- [ ] ## Prompt 37: Initial Launch Language Selection Gateway and DayCycleTheme Compatibility
Phase 2: Initial Launch Language Selection Gateway and DayCycleTheme Compatibility
Great, now we are creating the "Language Selection Screen" (LanguageSelectionScreen), which is fully compatible with our DayCycleTheme architecture, where the user can select their language when the app is first installed or change it whenever they want.
Please code according to the following requirements:
1. Initial Launch Gateway Logic:
   * When the app is opened for the first time, check selected_language_code on SharedPreferences.
   * If no language is saved, open this "Language Selection Screen" directly right after the Splash screen.
   * If the device's system language is one of the 9 languages, have it selected (highlighted) by default.
2. UI Design & DayCycleTheme Integration:
   * Background: Gradients of theme.topSkyColor and theme.horizonColor based on the device's time.
   * Title: "Dilinizi Seçin / Choose Your Language" (theme.textPrimary).
   * 9-Language Selection List (Glassmorphism Bento / Grid or List):
     * 🇹🇷 Türkçe, 🇬🇧 English, 🇩🇪 Deutsch, 🇫🇷 Français, 🇪🇸 Español, 🇮🇹 Italiano, 🇷🇺 Русский, 🇯🇵 日本語, 🇸🇦 العربية
   * Each language box should be lightly frosted glass (BackdropFilter), and the selected language should get a theme.accentColor border and background glow.
3. Saving and Transitioning to Onboarding:
   * A fixed "Continue" button at the very bottom of the screen (filled with theme.accentColor).
   * The moment the button is pressed, save the selected language to SharedPreferences, update the entire app language via LocaleProvider, and transition to Onboarding Step 1 with a smooth FadeTransition.
Could you provide the final code for this language selection screen that starts the entire app in 100% of the selected language, causes no overflow, and is RTL-compliant?

- [ ] ## Prompt 38: Language Settings (Slogans & Splash)
Language Settings
We want to keep the "ZeroSmoke" brand name fixed in our DayCycleTheme and localization (l10n) infrastructure, and integrate the main slogan and motivation patterns according to the 9 supported languages (.arb files).
Please add the following keys and their translations to the ARB files under lib/l10n/:
1. Key Definitions:
   * "appBrandName": "ZeroSmoke" (Will remain the same in all languages)
   * "appSlogan": The localized slogan for the respective language
   * "appSloganSub": The translation of the text "The journey to freedom and a clean breath." in 9 languages.
2. Languages and Slogan Translations:
   * tr: "Dumanı geride bırak, kendi rengini keşfet."
   * en: "Leave the smoke behind, discover your true colors."
   * de: "Lass den Rauch hinter dir, entdecke deine Farben."
   * fr: "Laissez la fumée derrière vous, révélez vos vraies couleurs."
   * es: "Deja atrás el humo, descubre tus verdaderos colores."
   * it: "Lascia il fumo alle spalle, scopri i tuoi veri colori."
   * ru: "Оставь дым позади, найди свои истинные цвета."
   * ja: "煙を手放し、あなた本来の色を見つけよう。"
   * ar: "اترك الدخان وراءك، واكتشف ألوانك الحقيقية."
3. SplashScreen Integration:
   * Make the static slogan Text widget inside SplashScreen dynamic using AppLocalizations.of(context)!.appSlogan.
   * Give the Text widget textAlign: TextAlign.center, maxLines: 2, and style: TextStyle(color: theme.textSecondary).
Could you provide the code that updates the ARB files and reads this dynamic key on the Splash screen?

- [ ] ## Prompt 39: Fixing Typography Breaks, Removing Duplicate Cards, and Bento Grid
Phase 1: Fixing Typography Breaks, Removing Duplicate Cards, and Bento Grid
We want to eliminate letter breaks ("IRADEN IN PER FORMA NSI 7 PUA N"), clean up duplicate cards, and transition to a Bento Grid architecture on the "Advanced Analysis" (AnalyticsDashboard) screen in our Flutter project.
Please make ONLY the following adjustments in the analysis screen code:
1. Bento Grid Skeleton (2x2 Layout):
   * Remove the massive cards stacked vertically one by one and the duplicate "Personalized Recovery Engine" card.
   * Place a compact 2x2 frosted glass card grid at the top of the screen:
     * Card 1: "Past Balance" -> ₺474,500 (Large clear number, no breaking)
     * Card 2: "Nicotine Load" -> 10.0 Packs/Year (Small "High Exposure" badge below)
     * Card 3: "Crisis Control" -> Resisted: 0 • Urge: 0.0/10
     * Card 4: "Willpower Performance" -> 7 Points • Beginner Level (Keep the title on a single line so letters don't break vertically)
2. Glass Card & Contrast Settings:
   * Card backgrounds: theme.isLightPhase ? Colors.white.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.08).
   * Titles: 12 sp, theme.textSecondary.
   * Numerical values: 20-22 sp, w700, theme.isLightPhase ? Color(0xFF0F172A) : Colors.white.
   * Protect Text widgets with FittedBox or flexible Expanded to prevent single vertical letter breaks.
Standardize this top grid while leaving the bottom charts and inflation area for the next step.

- [ ] ## Prompt 40: Horizontal Financial Chip Strip, Mood Chart, and PDF Integration
Phase 2: Horizontal Financial Chip Strip, Mood Chart, and PDF Integration
Great, now we are fully synchronizing the unreadable investment data, mood history chart, and PDF button in the lower half of the Advanced Analysis screen with DayCycleTheme.
Please complete the following components in the code:
1. Financial Investment & Purchasing Power (Horizontal Chip Strip):
   * Remove green/yellow text that is unreadable against a bright sky.
   * Place a single glass panel titled "Recovered Resource Equivalent" below the Bento cards:
     * Containing 3 horizontal chips side-by-side (Row): [ 💵 $2.11 ] [ 🪙 0.03g Gold ] [ 📈 Real Purchasing Power ]
     * Numbers should glow in a deep dark petroleum/green (Color(0xFF065F46)) during daytime hours, and in theme.accentColor tone at night.
2. Willpower & Mood History (Mood Bar Chart):
   * Fix the height and alignment of weekly emoji bars.
   * Dynamically color vertical bars with theme.accentColor powered by the time of day; make day names underneath (MON, TUE) theme.textSecondary.
3. Empty State and Export:
   * Turn the clock icon and "No crisis logs yet." text that appear when there are no crises in the "Past Crises" area into a minimal single-line info band.
   * Bind a share/export trigger summarizing current analysis data when the "PDF" icon in the AppBar is tapped.
Could you provide the final code of the Advanced Analysis page that doesn't extend unnecessarily in height, presents the whole picture on a single screen, and is fully compatible with DayCycleTheme?

- [ ] ## Prompt 41: Day Theme Revision
Day Theme Revision
In the DayCycleTheme architecture of our Flutter project, when sky gradients turn light blue during morning and midday hours (between 06:00 - 18:00), dark smoky cards and the blue/gray text inside them become unreadable (especially "3 YEARS", savings boxes, and the Certificates list).
Please integrate the "Daylight Glass" architecture into the theme system and relevant screens with the following rules:
1. DayCycleTheme Model Contrast:
   * Confirm the correctness of the check bool get isLightPhase => topSkyColor.computeLuminance() > 0.30;.
   * In the daytime phase (isLightPhase == true):
     * glassCardColor: Colors.white.withValues(alpha: 0.55)
     * glassBorderColor: Colors.white.withValues(alpha: 0.45)
     * textPrimary: Color(0xFF0F172A) (Deep graphite / night blue)
     * textSecondary: Color(0xFF334155) (Readable slate gray)
     * displayAccent: Color(0xFF0A2540) (High-contrast deep sapphire for counter main title)
     * badgeLabelColor: Color(0xFF0F766E) (Clear petroleum blue for counter sub-titles)
     * Preserve existing dark acrylic colors in the night phase.
2. Main Panel (Dashboard) Counter and Bento Cards:
   * Make the "3 YEARS" main title theme.isLightPhase ? theme.displayAccent : theme.accentColor.
   * Bind the "11 Months • 19 Days" sub-counter to theme.isLightPhase ? theme.textSecondary : Colors.white70, rescuing it from dark invisible gray.
   * Make the backgrounds of Savings and Smoke-Free boxes theme.glassCardColor; set labels to theme.badgeLabelColor and numbers to theme.textPrimary.
3. Certificates Screen Card Fix:
   * Remove the black/smoky block background of the cards in the list; make them transparent with theme.glassCardColor and BackdropFilter(blur: 10).
   * Change certificate titles from dark blue (unreadable against light blue sky) to theme.textPrimary (w700).
   * Make icon circles theme.isLightPhase ? Color(0xFF0284C7).withValues(alpha: 0.15) : Colors.white10.
4. Dropdown Right Menu (Drawer / Modal):
   * Make the background theme.isLightPhase ? Colors.white.withValues(alpha: 0.9) : Color(0xFF1E293B).
   * Directly bind pale yellow icons and unreadable light gray list texts to the theme.textPrimary contrast.
Could you provide the final revision code ensuring perfect WCAG AAA contrast throughout the entire day cycle (especially between 06:00 - 12:00)?

- [ ] ## Prompt 42: Counter Adjustment
Counter Adjustment
We want to create a high-performance modern glass dialog (MilestoneDetailModal) showing all time breakdowns (Year, Month, Day, Hour, Minute, Second, Millisecond) that opens when the counter card (3 YEARS box) on the main Panel screen in our Flutter project is tapped.
Please code according to the following architectural and design rules:
1. Performance & Timer Discipline (Millisecond Optimization):
   * NEVER RUN THE MILLISECOND COUNTER ON THE MAIN SCREEN. The timer should only start when this dialog opens (initState) and be instantly canceled when the dialog closes (dispose).
   * To prevent frequent redraws from burdening the CPU, update only the millisecond/second text inside the dialog using a ValueNotifier<int> or local Ticker.
2. Bento Grid Design and DayCycleTheme Integration:
   * Create a glass card opening in the center of the screen via showGeneralDialog, with a blurred background (BackdropFilter blur: 18).
   * Card Background: theme.isLightPhase ? Colors.white.withValues(alpha: 0.85) : Color(0xFF1E293B).withValues(alpha: 0.85).
   * Top Title: "Triumph of Time" (theme.textPrimary) and a micro badge showing the remaining time to the next milestone.
   * Time Matrix (2x3 or 3x2 Compact Grid):
     * [YEAR] [MONTH] [DAY]
     * [HOUR] [MINUTE] [SECOND : MILLISECOND]
     * The background of each box is light acrylic glass, numbers are 22 sp FontWeight.bold and fontFeatures: [FontFeature.tabularFigures()] (prevent numbers from jumping due to varying widths).
     * Number color: theme.isLightPhase ? Color(0xFF0F172A) : theme.accentColor.
3. Trigger and Bottom Buttons:
   * Wrap the counter card on the main screen with GestureDetector or InkWell and open this dialog on onTap.
   * Add an elegant "Close" icon and "Share in Your Story" button at the bottom of the dialog.
Could you provide the dialog code that is fully compatible with all day-cycle colors, does not heat up the device, and has a butter-smooth millisecond flow?

- [ ] ## Prompt 43: Main Screen Adjustment
Main Screen Adjustment
We want to transform the slogan into a pure typographic poster on the main Panel (Dashboard) screen in our Flutter project, and add a "Nearest Financial Goal" card and a single-tap "Water Tracking Bar" to the empty space at the bottom of the screen.
Please update the Panel screen code according to the following requirements:
1. Pure Typographic Manifesto Poster:
   * Remove all micro-labels (badge, header, etc.) at the top of the slogan box; keep only the motto itself.
   * Text Font Size: 18 sp, FontWeight.w700 (Bold), line height height: 1.35.
   * Background & Border: theme.glassCardColor frosted glass panel, with a 4 dp thick theme.accentColor vertical strip on its left side.
   * Contrast: Text color theme.isLightPhase ? Color(0xFF0F172A) : Colors.white. Highlighted words should glow with theme.accentColor.
2. Nearest Financial Goal Card (Below Risk of Stroke):
   * A component fetching the goal closest to the current savings amount among the user's goals in the database:
     * Title: Goal Name (E.g., "New Running Shoes") + Goal Amount.
     * Thin Linear Progress Bar: LinearProgressIndicator, active fill theme.accentColor, background slightly transparent.
     * Bottom-right text: "Remaining to Goal: X ₺ (%Y completed)".
     * Card style: theme.glassCardColor glass panel.
3. Compact Water Tracking Card (Quick Water Logger):
   * A minimal horizontal single-line glass box below the goal card:
     * Left: An interactive stylish water glass icon (Tapping adds +250 ml and triggers a micro-scale animation).
     * Middle/Right: "Daily Water Consumption" title and current amount in large numbers below: "[X.XX] L / [2.50] L".
     * A thin bottom indicator line that fills up as the amount increases.
4. DayCycleTheme and Overflow Discipline:
   * Ensure all text and numbers remain high-contrast (#0F172A and #0F766E) during daytime hours, and bright at night.
   * Wrap the screen with SingleChildScrollView to guarantee no overflows occur across different device sizes.
Could you provide the final code block with a clean design, strong poster feel, and utilizing the bottom space with these two functions?

- [ ] ## Prompt 44: Goal Card Adjustment
Goal Card Adjustment
We want to transform the "Nearest Financial Goal" card on the main Panel (Dashboard) screen in our Flutter project into a two-state hybrid component (FinancialGoalSmartCard) that dynamically changes depending on whether the user has a saved goal or not.
Please create the code for this card according to the following logic and design rules:
1. State Logic:
   * Query the user's nearest goal from the database/state (activeGoal != null).
2. STATE A: If No Goal (Empty / CTA State - Tap and Add Goal):
   * Card appearance: Frosted glass panel (theme.glassCardColor), border slightly transparent or dashed (Border.all(color: theme.accentColor.withValues(alpha: 0.4))).
   * Content (Row):
     * Left: Icons.add_task or Icons.track_changes_rounded icon (theme.accentColor) inside a circle with theme.accentColor.withValues(alpha: 0.15) background.
     * Middle (Column):
       * Title: "Set Yourself a Reward with Your Savings" (14 sp, w700, theme.textPrimary).
       * Description: "Tap to choose your goal with your accumulated money." (11 sp, theme.textSecondary).
     * Right: A small forward arrow icon (Icons.chevron_right, theme.textSecondary).
     * InkWell / GestureDetector: Tapping the card should directly navigate to the goal creation screen or modal (Navigator.push).
3. STATE B: If Goal Exists (Active Tracking State):
   * Title: Goal Name and target price (₺[X.XXX]).
   * Progress Bar: LinearProgressIndicator filling in proportion to current accumulated savings / target amount (Fill color: theme.accentColor).
   * Bottom Row: "Remaining: ₺[RemainingAmount] (%[Percentage] completed)" (12 sp, w600).
   * Tapping the card navigates to the general goals list.
4. DayCycleTheme Compatibility:
   * In daytime bright skies, texts should be dark graphite (#0F172A), and bright at night.
Could you provide the clean and reactive code of this hybrid card that drives the user to action and offers an elegant invitation when empty?

- [ ] ## Prompt 45: Time-Based User Greeting
Time-Based User Greeting
We want to add a dynamic greeting function (DynamicGreetingWidget) that changes based on the user's name and the current time of day to the main Panel (Dashboard) screen in our Flutter project.
Please refactor the existing Panel AppBar component according to the following requirements:
1. Dynamic Greeting Logic:
   * Determine 4 time periods based on device time:
     * 05:00 - 11:59: "Good morning, [Name]"
     * 12:00 - 17:59: "Good afternoon, [Name]"
     * 18:00 - 22:59: "Good evening, [Name]"
     * 23:00 - 04:59: "Peaceful nights, [Name]"
   * Fetch the user's name from Onboarding/Profile settings (UserPreferences); if no name exists, just say "Welcome".
   * Bind these greeting patterns to l10n (ARB) keys for 9-language support.
2. AppBar Left Area Hierarchy (Design):
   * Transform the Logo and "ZeroSmoke" area on the left into a two-line compact structure (Row -> Column):
     * Top Line: Dynamic greeting text (12 sp, FontWeight.w500, theme.textSecondary).
     * Bottom Line: "ZeroSmoke" brand title (18 sp, FontWeight.w800, theme.textPrimary).
   * Align using Expanded or Flexible so as not to crowd the trophy points badge and menu button on the right.
3. DayCycleTheme Contrast:
   * Make the greeting text dark slate (#334155) under morning/midday bright skies, and light white/gray (Colors.white70) under the night sky.
Could you write the clean code that offers a personalized greeting from the very top without wasting vertical space on the main screen?

- [ ] ## Prompt 46: Greeting Messages Adjustment
Greeting Messages Adjustment
We want to build a directive greeting engine (SmartGreetingEngine) for the main Panel (Dashboard) screen in our Flutter project that changes dynamically based on time, user data, and the state of the day.
Please code this structure with the following architecture:
1. Multi-Layer Dynamic Message Pool:
   * Define a list containing at least 4 different motivating alternatives for each time slot based on device time (Morning, Afternoon, Evening, Night).
   * Let each alternative include the user's name ({userName}).
   * Bind all these message templates to l10n ARB keys so they are localizable in 9 languages.
2. Smart Routing and Priority Logic:
   * Priority 1: If it is 15 minutes away from the "Hardest Crisis Hour" entered by the user in onboarding: "Critical hour is approaching [Name], grab a glass of water and focus on your willpower! 🛡️"
   * Priority 2: If it is midday and the user has not logged any water: "Good afternoon [Name], did you drink a glass of water to refresh your lungs and body? 💧"
   * Priority 3: If the above conditions do not apply, show a random message from the general motivation pool for that time slot.
3. UI & Touch Interaction (AppBar):
   * Position this text below or above the logo on the left side of the AppBar with 12-13 sp, theme.textSecondary.
   * When the text is tapped (InkWell/GestureDetector): If it is a water or crisis alert, trigger the relevant function (e.g., open the water counter).
   * Ensure the text is deep slate gray (#334155) during daytime (isLightPhase), and light gray at night.
Could you provide the code for this smart greeting component that ends monotony, drives the user to action, and works synchronously with DayCycleTheme?

- [ ] ## Prompt 47: Language Settings (Global L10N Implementation)
ROLE AND TASK:
You are a senior Flutter architect. You will clean up all hardcoded (static) texts in the project and directly create the l10n architecture working flawlessly in 9 languages (100% localized) within the file system.
PHASE 1: PROJECT SCAN AND EXTRACTION
   * Scan all files in the lib/ folder (especially Dashboard/Panel, Menu/Drawer, General Settings, Advanced Analysis, Biological Recovery, Awards and Goals, Counters, Dialogs).
   * Identify all static texts one by one in the UI, including Text('...'), titles, button labels, sub-units ("Day", "Hour", "Count", "Pack-Year"), manifesto sentences, and greeting texts.
PHASE 2: DIRECTLY CREATE L10N FILES
1. Create/update l10n.yaml in the project root directory if it doesn't exist:
   arb-dir: lib/l10n
   template-arb-file: app_en.arb
   output-localization-file: app_localizations.dart
2. Create ALL 9 of the following files completely under the lib/l10n/ folder and translate all keys staying true to the grammar, punctuation, and tone of each language:
   * app_en.arb, app_tr.arb, app_de.arb, app_fr.arb, app_es.arb, app_it.arb, app_ru.arb, app_ja.arb, app_ar.arb
   NOTE: Do not translate the brand name "ZeroSmoke" in any language; keep it fixed. Define dynamic parameters ({amount}, {rate}, {days}, etc.) as variables adhering to ARB format rules.
PHASE 3: REPLACE TEXTS IN SCREENS
   * Replace static texts in all scanned files with AppLocalizations.of(context)!.keyName.
   * Automatically add necessary import 'package:flutter_gen/gen_l10n/app_localizations.dart'; lines to the files.
PHASE 4: LANGUAGE SWITCHING STATE
   * Bind the mechanism that writes the selection to SharedPreferences and instantly updates the MaterialApp locale value when a language is selected in the Settings page (tr, en, de, fr, es, it, ru, ja, ar).
Create all these files personally in their respective directories, apply the code changes, and report the result.

- [ ] ## Prompt 48: Card Title Names (Health & Certificates)
Card Title Names
We want to prevent texts from being cut off with ellipses ("Pulse and...", "Blood Circulat...") due to narrow spaces on the "Biological Recovery" (HealthRecoveryScreen) and "Certificates" (CertificatesScreen) screens in our Flutter project, and give card layouts more breathing room.
Please refactor the relevant screen components with the following rules:
1. Biological Recovery Cards (Health Timeline Tile):
   * Take the title Text widget out of the single-line restriction: Give maxLines: 2, overflow: TextOverflow.ellipsis. Wrap with Expanded.
   * Optimize the "COMPLETED" Badge on the Right: Decrease padding (EdgeInsets.symmetric(horizontal: 8, vertical: 4)). Make font size 11 sp or show only Icons.check_circle_rounded.
   * Progress Timeline: Put SizedBox(width: 12) between the icon and text.
2. Certificates Cards (Certificate List Item):
   * Pull the fixed vertical height of the cards to 76 dp.
   * Text Hierarchy: Title: 14 sp, FontWeight.w700, maxLines: 2. Add small achievement detail below: 11 sp, theme.textSecondary.
   * Right Badge: Vertically center the certificate medallion icon on the right side.
3. DayCycleTheme Contrast:
   * Card background during the day: theme.isLightPhase ? Colors.white.withValues(alpha: 0.55) : Colors.white.withValues(alpha: 0.08).
   * Titles inside cards: #0F172A on light backgrounds, bright white/accent at night.
Could you provide the clean code that prevents titles from being cut off awkwardly in any language?

- [ ] ## Prompt 49: Day Cycle Theme Adjustment
Day Cycle Theme Adjustment
The DayCycleTheme architecture in our Flutter project is currently causing severe WCAG readability issues during daytime hours (against a light blue background). Because dark text is printed inside dark smoky cards, the interface is far from looking elite.
To make reading 100% clear across the entire application, rebuild the DayCycleTheme and GlassCard components according to these absolute rules:
1. Finalize the Luminance Engine:
   * Write a clear getter inside DayCycleTheme that measures background brightness:
     bool get isLightPhase => topSkyColor.computeLuminance() > 0.4;
2. Dynamic Glass Material Palette:
   * glassCardColor: Colors.white.withValues(alpha: 0.65) if isLightPhase, otherwise Colors.black.withValues(alpha: 0.40).
   * glassBorderColor: Colors.white.withValues(alpha: 0.8) if isLightPhase, otherwise Colors.white.withValues(alpha: 0.15).
   * Standardize BackdropFilter (Blur) to 16.0 across all cards.
3. High-Contrast Dynamic Typography:
   * textPrimary: Color(0xFF0F172A) if isLightPhase, otherwise Colors.white.
   * textSecondary: Color(0xFF475569) if isLightPhase, otherwise Colors.white70.
   * accentText: Color(0xFF0284C7) if isLightPhase, otherwise Color(0xFF38BDF8).
4. Application to All Screens:
   * Bind the Container backgrounds of all cards on Dashboard to the new glassCardColor structure.
   * Integrate the color values of all Text widgets into dynamic textPrimary, textSecondary, accentText.
Could you apply these changes to transform the app's daylight and night modes into overflow-free code that works flawlessly?