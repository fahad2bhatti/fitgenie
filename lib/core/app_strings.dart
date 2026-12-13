// lib/core/app_strings.dart
// All UI Strings — English + Roman Urdu

import 'package:flutter/foundation.dart';
import 'language_provider.dart';

class AppStrings {
  // ──────────────────────────────────────────
  // 📚 All String Maps
  // ──────────────────────────────────────────

  static const Map<String, String> _en = {
    // ==========================================
    // LANGUAGE SELECTION
    // ==========================================
    'language_select_title': 'Select Your Language',
    'language_english': 'English',
    'language_urdu': 'Roman Urdu',

    // ==========================================
    // WELCOME INTRO (new user, shown once before onboarding)
    // ==========================================
    'welcome_intro_tagline': 'Your AI-powered fitness companion',
    'welcome_back_generic': 'Welcome back!',
    'welcome_intro_greeting': 'Welcome, {name} 👋',
    'welcome_intro_subtitle':
        "Let's take a quick look at what FitGenie can do for you.",
    'welcome_feature_ai_title': 'AI Coach',
    'welcome_feature_ai_sub': 'Get personalized fitness advice, anytime.',
    'welcome_feature_workouts_title': 'Guided Workouts',
    'welcome_feature_workouts_sub':
        'Follow along with animated exercise demos.',
    'welcome_feature_nutrition_title': 'Nutrition Tracking',
    'welcome_feature_nutrition_sub':
        'Log meals and hit your calorie & protein goals.',
    'welcome_feature_progress_title': 'Progress Charts',
    'welcome_feature_progress_sub':
        'Watch your weight, workouts and streaks over time.',
    'welcome_get_started': 'Get Started',

    // ==========================================
    // ONBOARDING
    // ==========================================
    'onboarding_welcome': 'Hi {name} 👋',
    'onboarding_subtitle': "Let's personalize your FitGenie",
    'onboarding_gender': 'What is your gender?',
    'onboarding_gender_sub': 'This helps us calculate your nutrition goals.',
    'onboarding_age': 'How old are you?',
    'onboarding_age_sub': 'Drag the slider to set your age.',
    'onboarding_height': 'Height & Weight',
    'onboarding_height_sub': 'This is the foundation of your daily targets.',
    'onboarding_level': 'What is your fitness level?',
    'onboarding_level_sub': 'Workouts will be matched to your level.',
    'onboarding_goal': 'What is your main goal?',
    'onboarding_goal_sub': 'We will set calorie and macro targets accordingly.',
    'onboarding_next': 'Next',
    'onboarding_start': "Let's Go 🚀",
    'onboarding_back': 'Back',

    // ==========================================
    // LOGIN
    // ==========================================
    'login_error': 'Something went wrong. Please try again.',
    'login_success': 'Welcome back! 🎉',
    'login_welcome': 'Welcome back',
    'login_email_hint': 'Email Address',
    'login_password_hint': 'Password',
    'login_button': 'Sign In',
    'login_google': 'Continue with Google',
    'login_forgot': 'Forgot password?',
    'login_remember': 'Remember me',
    'login_signup': "Don't have an account?",
    'login_signup_free': 'Sign up free',
    'login_tagline': 'Transform your fitness journey',
    'login_or': 'OR',
    'login_terms_prefix': 'I agree to the ',
    'login_terms_link': 'Terms of Service & Privacy Policy',
    'login_terms_suffix': '.',
    'login_terms_required':
        'Please accept the Terms & Privacy Policy to continue.',
    'login_email_required': 'Please enter your email',
    'login_password_required': 'Please enter your password',
    'login_generic_error': 'Something went wrong. Please check your internet.',
    'login_google_error': 'Error signing in with Google.',
    'login_link_error': 'Could not open the link.',
    'login_reset_instructions':
        "Enter your email address and we'll send you a link to reset your password.",
    'login_reset_failed': 'Failed to send reset email',

    // ==========================================
    // AUTH
    // ==========================================
    'signup_title': 'Create Account',
    'signup_subtitle': 'Start your fitness journey today',
    'signup_button': 'Create Account',
    'signup_have_account': 'Already have an account?',
    'signup_sign_in': 'Sign In',
    'signup_google_hint': 'Want to use Google? Sign in from the login page.',
    'calories_which_meal': 'Which meal to add? 🍽️',
    'calories_save_template_desc': 'Turn current {mealType} into a saved meal.',
    'onboarding_years_suffix': 'years',
    'profile_live_label': 'LIVE',
    'auth_verify_email': 'Verify Your Email!',
    'auth_verify_sub':
        'We sent a verification link to your email. Please verify and then login.',
    'auth_check_again': 'Check Again',
    'auth_logout': 'Logout',

    // ==========================================
    // CHAT / AI COACH
    // ==========================================
    'chat_welcome':
        "👋 Hey {name}!\n\n🤖 I'm **FitGenie** — your personal AI Fitness Coach!\n\n━━━━━━━━━━━━━━━━━━━━━━━━\n\n🎯 **I can help you with:**\n\n💪 **Workouts**\n   Muscle-specific exercises & plans\n\n🍽️ **Nutrition**  \n   Diet plans & calorie guidance\n\n🔥 **Motivation**\n   Daily inspiration & tips\n\n📊 **Progress**\n   Track & improve\n\n━━━━━━━━━━━━━━━━━━━━━━━━\n\nUse the quick buttons below or type your question!\n\n**Let's get started! 🚀**",
    'chat_error':
        '❌ **Oops! Something went wrong.**\n\nPlease try again or check your internet connection.\n\n💡 Tip: You can also try the quick buttons below!',
    'chat_clear_title': 'Clear Chat?',
    'chat_clear_sub':
        'All messages will be deleted. This action cannot be undone.',
    'chat_clear': 'Clear',
    'chat_cancel': 'Cancel',
    'ad_chat_limit_title': 'Daily limit reached',
    'ad_chat_limit_body':
        'Your free messages for today are used up. Watch a short ad to get {count} more messages.',
    'ad_scan_title': 'Watch an ad to scan',
    'ad_scan_body':
        'Meal scanning is free with a short ad. Watch it to continue.',
    'ad_watch': 'Watch ad',
    'ad_not_completed': 'Ad was not completed.',
    'chat_about_title': 'FitGenie AI Coach',
    'chat_about_powered': 'Powered by AI',
    'chat_about_features': '🎯 Features:',
    'chat_about_workouts': '• Personalized workout plans',
    'chat_about_nutrition': '• Diet & nutrition advice',
    'chat_about_motivation': '• Motivation & tips',
    'chat_about_progress': '• Progress tracking help',
    'chat_about_data': '💡 Your data is used to personalize responses.',
    'chat_got_it': 'Got it!',
    'chat_online': 'Online • Ready to help',
    'chat_thinking': 'Thinking...',
    'chat_placeholder': 'Ask me anything about fitness...',
    'chat_send': 'Send',
    'chat_typing': 'FitGenie is thinking...',
    'chat_workout': 'Workout',
    'chat_diet': 'Diet Plan',
    'chat_motivate': 'Motivate',
    'chat_weight_loss': 'Weight Loss',
    'chat_muscle_gain': 'Muscle Gain',
    'chat_hydration': 'Hydration',
    'chat_recovery': 'Recovery',

    // ==========================================
    // SNACKBARS
    // ==========================================
    'snackbar_added': 'Added successfully! ✅',
    'snackbar_deleted': 'Deleted successfully! 🗑️',
    'snackbar_saved': 'Saved successfully! 💾',
    'snackbar_error': 'Something went wrong. Please try again.',
    'snackbar_offline': 'You are offline. Changes will sync when online.',

    // ==========================================
    // CALORIES SCREEN
    // ==========================================
    'calories_title': 'Nutrition 🍽️',
    'calories_sub': 'Track meals, macros & water',
    'calories_summary': "Today's Summary",
    'calories_water': 'Water Tracker',
    'calories_search': 'Search Food',
    'calories_saved': 'Saved Meals',
    'calories_scan': 'Scan Meal',
    'calories_goals': 'Goals',
    'calories_empty': 'No items added yet',
    'calories_custom': 'Custom manual entry',
    'calories_recent': 'Recent Foods',
    'calories_load_failed': 'Load failed: {error}',
    'calories_added_success': '{name} added ✅',
    'calories_scanned_success': '{name} scanned & added ✅',
    'calories_meal_empty_error': 'This meal has no items yet',
    'calories_template_saved': '{name} saved to library ✅',
    'calories_food_name_required': 'Food name is required',

    // ==========================================
    // DASHBOARD SCREEN
    // ==========================================
    'dashboard_greeting_morning': 'Good Morning',
    'dashboard_greeting_afternoon': 'Good Afternoon',
    'dashboard_greeting_evening': 'Good Evening',
    'dashboard_greeting_night': 'Good Night',
    'dashboard_quick_actions': 'Quick Actions',
    'dashboard_step_counter': 'Step Counter',
    'dashboard_calories_burned': 'Calories Burned',
    'dashboard_daily_goals': 'Daily Goals',
    'dashboard_weekly_activity': 'Weekly Activity',
    'dashboard_quick_log': 'Quick Log',
    'dashboard_workouts': 'Workouts',
    'dashboard_nutrition': 'Nutrition',
    'dashboard_ai_coach': 'AI Coach',
    'dashboard_progress': 'Progress',
    'dashboard_challenges': 'Challenges',
    'dashboard_scan_meal': 'Scan Meal',
    'dashboard_goal_achieved': 'Goal achieved!',
    'dashboard_steps_to_go': '{count} steps to go',
    'dashboard_protein_intake': 'Protein Intake',
    'dashboard_water_glasses': 'Water (glasses)',
    'dashboard_active_minutes': 'Active Minutes',
    'dashboard_calories_intake': 'Calories Intake',
    'dashboard_steps_added': '{count} steps added! 🎉',
    'dashboard_water_added': '+{count} glass(es) of water added! 💧',
    'dashboard_minutes_added': '{count} active minutes added! ⚡',
    'dashboard_coming_soon': 'Coming Soon',
    'dashboard_scanner_soon':
        'Meal Scanner will be a Premium feature — coming soon!',
    'dashboard_add_steps': 'Add Steps',
    'dashboard_add_water': 'Add Water',
    'dashboard_add_active_minutes': 'Add Active Minutes',
    'dashboard_enter_steps': 'Enter steps',
    'dashboard_enter_minutes': 'Enter minutes',
    'dashboard_current_water': 'Current: {current} / {goal} glasses',

    // ==========================================
    // WORKOUT SCREEN
    // ==========================================
    'workout_title': 'Workout',
    'workout_sub': 'Choose your training style 💪',
    'workout_quick': 'Quick Start',
    'workout_muscle': 'Muscle Groups',
    'workout_plans': 'Workout Plans',
    'workout_full': 'Full Body Workout',
    'workout_library': 'My Library',
    'workout_recent': 'Recent Workouts',
    'workout_loading': 'AI is generating your workout... 🤖',
    'workout_start': 'Start Workout',
    'workout_finish': 'Finish Workout',
    'workout_log': 'Log Set',
    'workout_complete': '🎉 Workout Complete!',
    'workout_rest': 'Rest Day 😴',
    'workout_ai_generating': 'AI is generating your workout... 🤖',
    'workout_wait': 'Please wait a moment',
    'workout_started': 'Workout started! 🔥',
    'workout_sets_logged': '{count} sets logged! 💪',
    'workout_select_exercise': 'Select Exercise First',
    'workout_save_sets': 'Save {count} Sets ✓',
    'workout_exit_confirm': 'Exit Workout?',
    'workout_exit_sub': 'Save or discard your progress?',
    'workout_discard': 'Discard',
    'workout_save_exit': 'Save & Exit',
    'workout_ai_plan': 'AI Suggested Plan',
    'workout_no_sets': 'No sets logged yet',
    'workout_tap_to_log': 'Tap + to log a set 💪',
    'workout_details': 'Details →',
    'workout_injury_warning':
        'Exercises with incorrect form can cause injury. Consider consulting a fitness professional before starting.',
    // ==========================================
    // LIBRARY SCREEN
    // ==========================================
    'library_title': 'My Library 📚',
    'library_sub': 'Custom workout library',
    'library_empty': 'No custom workouts yet',
    'library_empty_sub': 'Create your own workout routine.',
    'library_create': 'Create Workout',
    'library_create_first': 'Create First Workout',
    'library_delete_confirm': 'Delete Workout?',
    'library_delete_sub': 'This custom workout will be permanently deleted.',
    'library_delete_success': 'Workout deleted 🗑️',
    'library_edit': 'Edit Workout ✏️',
    'library_start': 'Start',
    'library_save': 'SAVE',
    'library_name_hint': 'Workout name e.g. My Chest Routine',
    'library_search_hint': 'Search exercises...',
    'library_selected': 'Selected Exercises',
    'library_exercise': 'Exercise',
    'library_config': 'Config',
    'library_planned': 'Planned Exercises',
    'library_logged': 'Logged Sets',
    'library_start_workout': 'Start Custom Workout',
    'library_workout_started': 'Custom workout started! 🔥',
    'library_workout_complete': '🎉 Workout Complete!',
    'library_workout_done': 'Custom workout done! 💪',
    'library_save_config': 'Save Config',
    'library_create_workout': 'Create Workout ➕',
    'library_edit_workout': 'Edit Workout ✏️',
    'library_workout_name_hint': 'Workout name e.g. My Chest Routine',
    'library_exit_workout': 'Exit Workout?',
    'library_exit_sub': 'Save or discard your workout progress?',
    'library_discard': 'Discard',
    'library_save_exit': 'Save & Exit',
    'library_finish': 'FINISH',
    'library_log_set': '🏋️ Log Set',
    'library_select_exercise': 'Select Exercise',
    'library_save_sets': 'Save Sets',
    'library_no_sets': 'No sets logged yet',

    // ==========================================
    // SAVED MEALS SCREEN
    // ==========================================
    'saved_title': 'Saved Meals 📚',
    'saved_picker': 'Choose Saved Meal 📚',
    'saved_empty': 'No saved meals yet',
    'saved_empty_sub': 'Save your meals to add them with one tap.',
    'saved_delete_confirm': 'Delete Saved Meal?',
    'saved_delete_sub': '"{name}" will be deleted.',
    'saved_delete_success': 'Saved meal deleted 🗑️',
    'saved_choose': 'Tap to add this meal',

    // ==========================================
    // PROFILE SCREEN
    // ==========================================
    'profile_title': 'Profile',
    'profile_edit': 'Edit Profile',
    'profile_stats': 'Body Stats',
    'profile_goals': 'Daily Goals',
    'profile_settings': 'Settings',
    'profile_notifications': 'Notification Settings',
    'profile_about': 'About',
    'profile_delete': 'Delete Account',
    'profile_logout': 'Logout',
    'profile_photo': 'Profile Photo',
    'profile_take': 'Take Photo',
    'profile_gallery': 'Choose from Gallery',
    'profile_remove': 'Remove Photo',
    'profile_language': 'Language',
    'profile_language_sub': 'Change app language',
    'profile_take_sub': 'Use camera',
    'profile_gallery_sub': 'Select from photos',
    'profile_remove_sub': 'Delete current photo',
    'profile_gfit_disconnect_title': 'Disconnect Google Fit?',
    'profile_gfit_disconnect_body':
        'Steps will be tracked using phone sensor only. Background step counting will stop.',
    'profile_gfit_disconnect_action': 'Disconnect',
    'profile_gfit_disconnected': 'Google Fit disconnected',
    'profile_version': 'FitGenie v2.0.0',
    'pro_title': 'FitGenie Pro',
    'pro_subtitle': 'Unlock more scans, AI coaching and an ad-free app.',
    'pro_feature_scans': 'More daily meal scans',
    'pro_feature_chat': 'More AI coach messages',
    'pro_feature_ads': 'No ads across FitGenie',
    'pro_feature_programs': 'Premium training programs',
    'pro_choose_plan': 'Choose your plan',
    'pro_monthly': 'Monthly',
    'pro_yearly': 'Yearly',
    'pro_continue': 'Continue',
    'pro_restore': 'Restore purchases',
    'pro_loading': 'Connecting to Google Play…',
    'pro_unavailable':
        'Could not connect to Google Play. Check your internet and retry.',
    'pro_pending':
        'Payment is processing. Pro will activate after Google Play confirms it.',
    'pro_cancelled': 'Purchase cancelled.',
    'pro_active': 'Your Pro subscription is active.',
    'pro_no_restore': 'No active purchase was found for this account.',
    'pro_terms': 'Payment is charged to your Google Play account.',
    'pro_restore_done': 'Purchases restored.',
    'pro_badge': 'PRO',
    'pro_upgrade_cta': 'Upgrade to Pro',
    'pro_active_title': 'Pro is active',
    'pro_active_sub': 'All Pro features are unlocked on this account.',
    'pro_per_month': 'per month',
    'pro_per_year': 'per year',
    'pro_not_now': 'Not now',
    'pro_scan_limit_title': 'Daily scan limit reached',
    'pro_scan_limit_body':
        'Free plan includes {count} meal scans per day. Upgrade to Pro for {proCount} scans a day, more AI coach messages and no ads.',
    'pro_scan_limit_pro_body':
        'You have used all {count} Pro scans for today. Your scans reset tomorrow.',
    'pro_ok': 'OK',
    'profile_pro_title': 'FitGenie Pro',
    'profile_pro_sub_free':
        'Upgrade for more scans, premium programs and no ads',
    'profile_pro_sub_active': 'Active — thanks for supporting FitGenie',
    'profile_customize_reminders': 'Customize your reminders',
    'profile_app_info': 'App info & version',
    'profile_delete_sub': 'Permanently delete your account & data',
    'profile_delete_confirm_title': 'Delete Account',
    'profile_delete_forever': 'Delete Forever',
    'profile_deleting': 'Deleting account...',
    'profile_fitness_level': 'Fitness Level',
    'profile_goal': 'Goal',
    'profile_edit_body_stats': 'Edit Body Stats',
    'profile_gender': 'Gender',
    'profile_edit_goals': 'Edit Goals',
    'profile_logout_confirm_title': 'Logout',
    'profile_logout_confirm_body': 'Are you sure you want to logout?',
    'profile_today_steps': "Today's Steps",
    'profile_about_version': 'Version 2.0.7\n\nYour AI Fitness Coach! 💪',

    // ==========================================
    // PROGRESS SCREEN
    // ==========================================
    'progress_title': '📊 Weekly Report',
    'progress_sub': 'Track your fitness journey',
    'progress_workouts': 'Workouts This Week',
    'progress_calories': 'Calories This Week',
    'progress_protein': 'Protein This Week',
    'progress_weight': 'Weight Trend',
    'progress_best': 'Best Day This Week!',
    'progress_insight': 'AI Insights',
    'progress_get': 'Get Insight',
    'progress_loading': 'Loading...',
    'progress_stats': '🏆 All Time Stats',
    'progress_total': 'Total Workouts',
    'progress_streak': 'Current Streak',
    'progress_best_streak': 'Best Streak',
    'progress_weight_logged': 'Weight logged! 💪',
    'progress_log_weight': 'Log Weight',
    'progress_weight_kg': 'Weight (kg)',
    'progress_cancel': 'Cancel',
    'progress_save': 'Save',
    'progress_tap_insight': 'Tap "Get Insight" for AI analysis',
    'progress_tap_log': 'Tap + to log new weight',
    'progress_today': 'TODAY',
    'progress_avg_calories': 'Avg Calories',
    'progress_avg_protein': 'Avg Protein',
    'progress_per_day': 'per day',
    'progress_days': 'days',
    'progress_best_day': 'Best Day This Week!',
    'progress_daily_breakdown': '📋 Daily Breakdown',

    // ==========================================
    // NOTIFICATIONS SCREEN
    // ==========================================
    'notifications_title': 'Notification Settings',
    'notifications_sub': 'Customize your reminders',
    'notifications_saved': '✅ Notification settings saved!',
    'notifications_error': '❌ Error saving settings: {error}',
    'notifications_test': '🔔 Test Notification',
    'notifications_test_body': 'Notifications are working perfectly!',
    'notifications_workout': 'Workout Reminder',
    'notifications_workout_sub': 'Daily morning workout reminder',
    'notifications_water': 'Water Reminders',
    'notifications_water_sub': 'Stay hydrated throughout the day',
    'notifications_lunch': 'Lunch Reminder',
    'notifications_lunch_sub': 'Remind to log lunch calories',
    'notifications_motivation': 'Daily Motivation',
    'notifications_motivation_sub': 'Get inspired with motivational quotes',
    'notifications_evening': 'Evening Reminder',
    'notifications_evening_sub': 'Remind to complete daily tracking',
    'notifications_time': '⏰ Time',
    'notifications_remind_every': '🔄 Remind every',
    'notifications_hour': '1 hour',
    'notifications_hours': '{count} hours',
    'notifications_save': '💾 Save Settings',
    'notifications_test_tooltip': 'Test Notification',

    // ==========================================
    // CHALLENGES SCREEN
    // ==========================================
    'challenges_title': '🎯 Challenges',
    'challenges_daily': 'Daily',
    'challenges_weekly': 'Weekly',
    'challenges_badges': 'Badges',
    'challenges_completed': 'Completed',
    'challenges_all': 'All challenges completed! 🎉',
    'challenges_level': 'Level {level}',
    'challenges_xp': '{xp} XP',
    'challenges_next_level': '{xp} XP to Level {level}',
    'challenges_unlocked': 'Unlocked ({count})',
    'challenges_locked': 'Locked ({count})',
    'challenges_streak': 'Streak',
    'challenges_workouts': 'Workouts',
    'challenges_badges_count': 'Badges',
    'challenges_weekly_info': "This Week's Challenges",
    'challenges_weekly_reset': 'Resets every Monday',

    // ==========================================
    // SPLASH SCREEN
    // ==========================================
    'splash_loading': 'Loading...',
    'splash_initializing': 'Initializing',
    'splash_tagline': 'Your AI Fitness Coach',
    // ==========================================
    // MEAL SCANNER
    // ==========================================
    'scanner_title': '🍽️ Meal Scanner',
    'scanner_hint': 'Take a photo of your meal or select from gallery',
    'scanner_camera': 'Camera',
    'scanner_gallery': 'Gallery',
    'scanner_loading': 'AI is analyzing your meal... 🤖',
    'scanner_error': 'Analysis failed: {error}',
    'scanner_add': "Add to Today's Calories",
    'scanner_health': 'Health Tip',
    'scanner_quantity': 'Quantity',
    'scanner_pick_error': 'Could not pick image: {error}',
    'scanner_barcode_not_found':
        'This product was not found in the Open Food Facts database. Try a photo or add manually.',
    'scanner_barcode_error': 'Barcode lookup failed. Try again.',
    'scanner_added': '{food} added! (+{calories} cal)',
    'scanner_barcode_found': 'Product found via barcode',
    'scanner_placeholder':
        'Take a photo of your meal, or scan a packet barcode',
    'scanner_scan_barcode': 'Scan Barcode (packaged food)',
    'scanner_protein': 'Protein',
    'scanner_carbs': 'Carbs',
    'scanner_fat': 'Fat',
    'scanner_fiber': 'Fiber',
    'scanner_kcal': 'kcal',
    'scanner_barcode_title': 'Scan Barcode',
    'scanner_barcode_hint': 'Place the packet barcode inside the frame',
    'exercise_library_title': 'Exercise Library',
    'exercise_search_hint': 'Search exercises...',
    'exercise_all': 'All',
    'exercise_no_results':
        'No exercises found in this category. Try another category.',
    'exercise_primary_muscles': 'Primary Muscles',
    'exercise_secondary_muscles': 'Secondary Muscles',
    'exercise_equipment': 'Equipment',
    'exercise_how_to': 'How to do it',

    // ==========================================
    // FOOD SEARCH
    // ==========================================
    'food_search_title': 'Search Food 🔎',
    'food_search_hint': 'Search e.g. anda, roti, daal, biryani...',
    'food_search_empty': 'No food found',
    'food_search_empty_sub': 'Try another keyword like anda, roti, daal',
    'food_search_results': '{count} foods found',
    'food_search_estimated': 'Estimated',
    'food_search_calculated': 'Calculated Nutrition',
    'food_search_quantity': 'Quantity',
    'food_search_meal_type': 'Meal Type',
    'food_search_breakfast': '🍳 Breakfast',
    'food_search_lunch': '🍛 Lunch',
    'food_search_dinner': '🍽️ Dinner',
    'food_search_snacks': '🍿 Snacks',
    'food_search_add': 'Add to Meal',
    'food_search_all': 'All',

    // ==========================================
    // WORKOUT DETAIL SCREEN
    // ==========================================
    'workout_detail_title': 'Workout Details 🕐',
    'workout_detail_completed': 'Completed',
    'workout_detail_active': 'Active',
    'workout_detail_sets': 'sets',
    'workout_detail_volume': 'Volume',
    'workout_detail_calories': 'Calories',
    'workout_detail_planned': '📋 Planned Exercises',
    'workout_detail_performed': '💪 Performed Exercises',
    'workout_detail_all_sets': '🧾 All Logged Sets',
    'workout_detail_repeat': 'Repeat Workout',
    'workout_detail_no_sets': 'No set data available',
    'workout_detail_no_logs': 'No set logs found',
    'workout_detail_minutes': 'min',

    // ==========================================
    // WORKOUT PLAN SCREEN
    // ==========================================
    'workout_plan_overview': 'Plan Overview',
    'workout_plan_target': 'Target Muscles',
    'workout_plan_exercises': 'Exercises in this Plan',
    'workout_plan_start': 'Start This Workout',
    'workout_plan_total_sets': 'Total Sets',
    'workout_plan_minutes': 'Minutes',
    'workout_plan_gifs_on': 'GIFs ON',
    'workout_plan_gifs_off': 'GIFs OFF',
    'workout_plan_rest': '{sec}s rest',
    'workout_plan_cal_min': '{cal} cal/min',
    'workout_plan_tap_guide': 'Tap for full form guide →',

    // ==========================================
    // MUSCLE GROUP EXERCISES
    // ==========================================
    'muscle_exercises_title': '{emoji} {name}',
    'muscle_exercises_count': '{count} Exercises',
    'muscle_exercises_sub': 'with animated demos 🎬',
    'muscle_exercises_gifs_on': 'GIFs ON',
    'muscle_exercises_gifs_off': 'GIFs OFF',
    'muscle_exercises_loading': 'Loading...',
    'muscle_exercises_full_guide': 'Full Guide →',
    'muscle_exercises_how_to': '📝 How to Perform',
    'muscle_exercises_tips': '💡 Pro Tips',
    'muscle_exercises_mistakes': '⚠️ Common Mistakes',
    'muscle_exercises_coming_soon': 'Detailed guide coming soon!',
    'muscle_exercises_target': 'Target Muscles',
    'muscle_exercises_equipment': 'Equipment',
    'muscle_exercises_tempo': 'Tempo: {tempo}',
    'muscle_exercises_cal_per_min': '{cal} cal/min',
    'muscle_exercises_difficulty': 'Difficulty',

    // ==========================================
    // MISC LABELS (batch 2 fix)
    // ==========================================
    'calories_save_goals': 'Save Goals',
    'workout_choose_exercise': 'Choose exercise...',
    'label_sets': 'Sets',
    'label_reps': 'Reps',
    'label_reps_time': 'Reps / Time',
    'label_weight_kg': 'Weight (kg)',
    'workout_great_job': 'Great job bhai!',
    'library_sets_logged': 'Sets logged: {count}',
    'library_duration_min': 'Duration: {min} min',
    'progress_goal_calories': 'Goal: {value}',
    'progress_goal_protein': 'Goal: {value}g',
    'dashboard_steps_label': 'steps',
    'dashboard_goal_steps': 'Goal: {value}',
    'dashboard_goal_calories': 'Goal: {value}',
    'dashboard_kcal': 'kcal',
    'login_reset_password': 'Reset Password',
    'login_send': 'Send',

    // ==========================================
    // GENERAL / COMMON
    // ==========================================
    'cancel': 'Cancel',
    'save': 'Save',
    'delete': 'Delete',
    'edit': 'Edit',
    'close': 'Close',
    'done': 'Done',
    'ok': 'OK',
    'loading': 'Loading...',
    'retry': 'Retry',
    'no_data': 'No data available',
    'search': 'Search...',

    // ==========================================
    // ERRORS
    // ==========================================
    'error_network': 'Network error. Please check your connection.',
    'error_auth': 'Authentication failed. Please try again.',
    'error_unknown': 'Something went wrong. Please try again.',
    'error_empty': 'Please fill in all fields.',
    'error_invalid_email': 'Please enter a valid email address.',
    'error_invalid_password': 'Password must be at least 8 characters.',
    'workout_today': 'Today',
    'workout_fallback_type': 'Workout',
    'workout_rest_subtitle': 'Recovery & stretch today',
    'breathe_in': 'Breathe in',
    'breathe_out': 'Breathe out',
    'skip': 'Skip',
    'breathing_intro_toggle': 'Breathing intro',
    'workout_ai_subtitle': 'AI will generate your workout plan',
    'workout_full_desc': 'All muscles covered in one session',
    'workout_my_workout_fallback': 'My Workout',
    'workout_view_all': 'View All',
    'workout_recently': 'Recently',
    'workout_yesterday': 'Yesterday',
    'workout_days_ago': '{days} days ago',
    'workout_plan_fallback': 'Could not generate plan. Start manually! 💪',
    'workout_set_label': 'Set {current} of {total}',
    'workout_stat_sets': 'Sets',
    'workout_stat_minutes': 'Minutes',
    'library_min_exercise': 'Select at least 1 exercise',
    'library_update_success': 'Workout updated successfully ✅',
    'library_save_success': 'Workout saved successfully ✅',
    'library_exercise_fallback': 'Exercise',
    'library_reps_hint': 'Example: 12 or 45 sec',
    'library_workout_progress': 'Workout Progress',
    'challenge_daily_calories_title': 'Hit Calorie Goal',
    'challenge_daily_calories_desc': 'Reach your daily calorie target',
    'challenge_daily_protein_title': 'Protein Power',
    'challenge_daily_protein_desc': 'Reach your protein goal',
    'challenge_daily_workout_title': 'Workout Warrior',
    'challenge_daily_workout_desc': 'Complete at least 1 workout',
    'challenge_daily_water_title': 'Stay Hydrated',
    'challenge_daily_water_desc': 'Drink {goal} glasses of water',
    'challenge_daily_log_title': 'Track Everything',
    'challenge_daily_log_desc': 'Log calories, protein & water',
    'challenge_weekly_workouts_title': '5 Day Warrior',
    'challenge_weekly_workouts_desc': 'Complete 5 workouts this week',
    'challenge_weekly_streak_title': 'Consistency King',
    'challenge_weekly_streak_desc': 'Maintain a 7 day streak',
    'challenge_weekly_protein_title': 'Protein Champion',
    'challenge_weekly_protein_desc': 'Hit protein goal 5 days',
    'achievement_first_workout_title': 'First Step',
    'achievement_first_workout_desc': 'Complete your first workout',
    'achievement_workout_10_title': 'Getting Strong',
    'achievement_workout_10_desc': 'Complete 10 workouts',
    'achievement_workout_50_title': 'Fitness Freak',
    'achievement_workout_50_desc': 'Complete 50 workouts',
    'achievement_workout_100_title': 'Iron Man',
    'achievement_workout_100_desc': 'Complete 100 workouts',
    'achievement_streak_3_title': 'On Fire',
    'achievement_streak_3_desc': 'Maintain a 3 day streak',
    'achievement_streak_7_title': 'Week Warrior',
    'achievement_streak_7_desc': 'Maintain a 7 day streak',
    'achievement_streak_30_title': 'Unstoppable',
    'achievement_streak_30_desc': 'Maintain a 30 day streak',
    'achievement_streak_100_title': 'Legend',
    'achievement_streak_100_desc': 'Maintain a 100 day streak',
    'achievement_calories_10000_title': 'Fuel Master',
    'achievement_calories_10000_desc': 'Log 10,000 total calories',
    'achievement_calories_100000_title': 'Nutrition Pro',
    'achievement_calories_100000_desc': 'Log 100,000 total calories',
    'achievement_protein_1000_title': 'Protein Lover',
    'achievement_protein_1000_desc': 'Log 1,000g protein',
    'achievement_protein_10000_title': 'Muscle Builder',
    'achievement_protein_10000_desc': 'Log 10,000g protein',
    'achievement_early_bird_title': 'Early Bird',
    'achievement_early_bird_desc': 'Log breakfast before 8 AM',
    'achievement_perfect_day_title': 'Perfect Day',
    'achievement_perfect_day_desc': 'Hit all daily goals in one day',
    'challenges_progress_label': 'Progress: {current}/{required}',
    'workout_plan_exercises_label': 'Exercises',
    'dashboard_user_fallback': 'User',
    'dashboard_step_tap_enable': 'Tap to enable',
    'dashboard_step_initializing': 'Initializing...',
    'dashboard_step_sensor_unavailable': 'Sensor unavailable',
    'dashboard_step_googlefit_live': 'Google Fit • Live',
    'dashboard_step_walking_live': 'Walking • Live',
    'dashboard_step_idle': 'Idle',
    'dashboard_step_use_real_device': 'Use real device',
    'dashboard_step_sensor_error': 'Sensor error',
    'dashboard_step_tracking': 'Tracking',
    'dashboard_google_fit': 'Google Fit',
    'dashboard_pedometer': 'Pedometer',
    'dashboard_sync_badge': 'SYNC',
    'dashboard_enable_step_tracking': 'Enable Step Tracking',
    'dashboard_add_steps_manually': 'Add Steps Manually',
    'dashboard_weekday_initials': 'M,T,W,T,F,S,S',
    'dashboard_stat_steps': 'Steps',
    'dashboard_stat_water': 'Water',
    'dashboard_stat_active': 'Active',
    'onboarding_error': 'Something went wrong: {error}',
    'onboarding_lang_subtitle': 'You can change this later in Settings',
    'onboarding_lang_en_desc': 'Everything in English',
    'onboarding_lang_ur_desc': 'Everything in Roman Urdu',
    'onboarding_height_label': 'Qad',
    'onboarding_weight_label': 'Weight',
    'onboarding_feet_label': 'Feet',
    'onboarding_inches_label': 'Inches',
    'onboarding_level_beginner_desc': 'Just getting started',
    'onboarding_level_intermediate_desc': 'Been active for a few months',
    'onboarding_level_advanced_desc': 'Training regularly',
    'profile_googlefit_connected': 'Google Fit connected!',
    'profile_connection_failed': 'Connection failed. Try again.',
    'profile_generic_error': 'Error: {error}',
    'profile_no_image_selected': 'No image selected',
    'profile_photo_updated': 'Photo updated!',
    'profile_upload_failed': 'Failed to upload',
    'profile_photo_removed': 'Photo removed',
    'profile_disconnect_googlefit': 'Disconnect Google Fit',
    'profile_connect_googlefit': 'Connect Google Fit',
    'profile_delete_account_warning':
        'This will permanently delete your account and ALL data including:\n\n• Workouts & custom plans\n• Nutrition logs & saved meals\n• Profile & goals\n• AI chat history\n\nA Pro subscription does NOT cancel with the account. Cancel it in Google Play first.\n\nThis action CANNOT be undone.',
    'profile_relogin_required':
        'Please logout and login again, then try deleting.',
    'profile_delete_account_error': 'Error deleting account. Please try again.',
    'profile_profile_updated': 'Profile updated!',
    'profile_profile_update_failed': 'Failed to update profile',
    'profile_stats_updated': 'Stats updated!',
    'profile_stats_update_failed': 'Failed to update stats',
    'profile_goals_updated': 'Goals updated!',
    'profile_goals_update_failed': 'Failed to update goals',
    'workout_detail_unknown_date': 'Unknown date',
    'food_search_fiber': 'Fiber',
    'calories_field_calories': 'Calories',
    'calories_field_protein': 'Protein',
    'calories_field_carbs': 'Carbs',
    'calories_field_fats': 'Fats',
    'authsvc_enter_password': 'Please enter your password.',
    'authsvc_pw_min': 'Password must be at least 8 characters.',
    'authsvc_pw_upper':
        'Password must contain at least one uppercase letter (A-Z).',
    'authsvc_pw_lower':
        'Password must contain at least one lowercase letter (a-z).',
    'authsvc_pw_number': 'Password must contain at least one number (0-9).',
    'authsvc_pw_special':
        'Password must contain at least one special character (!@#\$%^&*).',
    'authsvc_enter_name': 'Please enter your name.',
    'authsvc_name_short': 'Name must be at least 2 characters.',
    'authsvc_name_long': 'Name is too long (max 50 characters).',
    'authsvc_too_many_attempts':
        'Too many attempts. Please try again in {seconds} seconds.',
    'authsvc_google_cancelled': 'Google Sign-in was cancelled.',
    'authsvc_welcome_user': 'Welcome {name}! 🎉',
    'authsvc_google_failed': 'Google Sign-in failed. Please try again.',
    'authsvc_google_failed_net':
        'Google Sign-in failed. Please check your internet connection.',
    'authsvc_enter_email': 'Please enter your email.',
    'authsvc_invalid_email': 'Please enter a valid email address.',
    'authsvc_welcome_back': 'Welcome back! 🎉',
    'authsvc_generic_net':
        'Something went wrong. Please check your internet connection.',
    'authsvc_pw_mismatch': 'Passwords do not match.',
    'authsvc_signup_ok': 'Account created! Please verify your email. 🎉',
    'authsvc_signup_failed': 'Signup failed. Please try again.',
    'authsvc_reset_sent': 'Password reset link has been sent to your email! 📧',
    'authsvc_generic_retry': 'Something went wrong. Please try again.',
    'authsvc_not_logged_in': 'User is not logged in.',
    'authsvc_name_updated': 'Name updated successfully! ✅',
    'authsvc_name_update_failed': 'Failed to update name. Please try again.',
    'authsvc_verify_sent':
        'Verification email sent. Please check your inbox! 📧',
    'authsvc_email_update_failed': 'Failed to update email. Please try again.',
    'authsvc_pw_updated': 'Password updated successfully! 🔐',
    'authsvc_pw_update_failed':
        'Failed to update password. Please log in again and retry.',
    'authsvc_deleted': 'Account deleted successfully.',
    'authsvc_delete_failed':
        'Failed to delete account. Please log in again and retry.',
    'authsvc_err_email_in_use':
        'This email is already registered. Please sign in instead.',
    'authsvc_err_invalid_email': 'The email address is not valid.',
    'authsvc_err_weak_pw':
        'Password is too weak. Please choose a stronger password.',
    'authsvc_err_no_user': 'No account found with this email address.',
    'authsvc_err_wrong_pw': 'Incorrect password. Please try again.',
    'authsvc_err_bad_cred': 'Incorrect email or password. Please try again.',
    'authsvc_err_disabled':
        'This account has been disabled. Please contact support.',
    'authsvc_err_too_many':
        'Too many attempts. Please wait a moment and try again.',
    'authsvc_err_network':
        'Network error. Please check your internet connection.',
    'authsvc_err_recent_login': 'Please log in again to complete this action.',
    'authsvc_err_not_allowed':
        'This sign-in method is not enabled. Please contact support.',
    'disclaimer_title': 'Health & Nutrition Disclaimer',
    'disclaimer_body':
        'FitGenie provides general fitness and nutrition guidance for informational purposes only. It is not medical or dietary advice and is not a substitute for professional diagnosis or treatment.\n\nCalorie, macro, and nutrition data — including AI Meal Scanner results and food search estimates — are AI-generated or database-sourced estimates and may not be fully accurate. FitGenie does not verify allergen information; if you have food allergies or intolerances, always check ingredients yourself before eating.\n\nPlease consult a qualified healthcare professional or registered dietitian before starting any new workout or nutrition program, especially if you have any existing medical condition, food allergy, or are pregnant.',
    'disclaimer_agree': 'I Understand & Agree',
    'disclaimer_banner':
        'For informational purposes only. Not a substitute for professional medical or dietary advice.',
    'push_morning_title': '💪 Morning Workout Time!',
    'push_morning_body': 'Good morning! Time to crush your workout!',
    'push_workout_channel': 'Workout Reminders',
    'push_workout_channel_desc': 'Daily workout reminders',
    'push_lunch_title': '🍽️ Log Your Lunch!',
    'push_lunch_body': 'Don\'t forget to log your lunch calories!',
    'push_calorie_channel': 'Calorie Reminders',
    'push_calorie_channel_desc': 'Reminders to log your meals',
    'push_motivation_title': '🔥 Daily Motivation',
    'push_motivation_channel': 'Daily Motivation',
    'push_motivation_channel_desc': 'Daily motivational quotes',
    'push_evening_title': '🌙 Evening Check-in',
    'push_evening_body': 'Log your dinner & complete today\'s tracking! 📊',
    'push_water_title': '💧 Stay Hydrated!',
    'push_water_body': 'Time to drink a glass of water!',
    'push_water_channel': 'Water Reminders',
    'push_water_channel_desc': 'Reminders to drink water',
    'push_instant_channel': 'Instant Notifications',
    'push_instant_channel_desc': 'Instant notifications',
    'push_goal_title': '🎉 Goal Achieved!',
    'push_goal_body': 'Congratulations! You completed your {goal} goal!',
    'push_done_title': '💪 Workout Complete!',
    'push_done_body': 'Great job! You crushed your workout today!',
    'push_quote_1': 'The only bad workout is the one that didn\'t happen! 💪',
    'push_quote_2':
        'Your body can do it. It\'s your mind you need to convince! 🧠',
    'push_quote_3': 'Sore today, strong tomorrow! 🔥',
    'push_quote_4':
        'Don\'t stop when you\'re tired. Stop when you\'re done! 🏆',
    'push_quote_5':
        'Fitness is not about being better than someone else. It\'s about being better than you used to be! ⭐',
    'push_quote_6':
        'The pain you feel today will be the strength you feel tomorrow! 💥',
    'push_quote_7':
        'Push yourself because no one else is going to do it for you! 🚀',
    'push_quote_8': 'Success starts with self-discipline! 🎯',
    'push_quote_9': 'Make yourself proud! 👏',
    'push_quote_10': 'Believe in yourself and all that you are! ✨',
    'food_search_serving_label': 'Serving: {qty}',
    'scanner_camera_gallery_hint': 'Tap camera to click or pick from gallery',
    'lang_select_continue_en': 'Continue',
    'lang_select_continue_ur': 'Continue',
    'shell_nav_home': 'Home',
    'shell_nav_nutrition': 'Nutrition',
    'shell_nav_workout': 'Workout',
    'shell_nav_progress': 'Progress',
    'shell_nav_profile': 'Profile',
    'shell_champ_fallback': 'Champ',
    'shell_ai_coach_title': 'FitGenie AI Coach',
    'shell_about_ai_coach': 'About AI Coach',

    // ==========================================
    // GENDER / LEVEL / GOAL (display labels)
    // ==========================================
    'gender_male': 'Male',
    'gender_female': 'Female',
    'gender_other': 'Other',
    'level_beginner': 'Beginner',
    'level_intermediate': 'Intermediate',
    'level_advanced': 'Advanced',
    'goal_lose_weight': 'Lose Weight',
    'goal_build_muscle': 'Build Muscle',
    'goal_maintain': 'Maintain',
    'goal_get_fit': 'Get Fit',
    'onboarding_change_later': 'You can change this later in Settings',
    'unit_cm': 'cm',
    'unit_ft_in': 'ft/in',

    // ==========================================
    // OFFLINE / SET TIMER / STEPS WIDGETS
    // ==========================================
    'offline_banner': 'You are offline',
    'offline_mode': 'Offline Mode',
    'offline_sync_hint': 'data will sync when online',
    'set_weight': 'Weight',
    'set_reps': 'Reps',
    'set_failure': 'Went to failure?',
    'set_finish': 'Finish Set ✅',
    'set_start': 'Start Set',
    'set_log': 'Log Set',
    'set_save_error': 'Set could not be saved, try again',
    'timer_in_progress': 'SET IN PROGRESS',
    'timer_ready': 'READY',
    'timer_rest': 'REST',
    'timer_skip_rest': 'Skip Rest',
    'timer_go_next': 'GO! NEXT SET',
    'steps_title': 'Step Counter',
    'steps_enable_permission': 'Enable Permission',
    'steps_of_goal': 'of {goal}',
    'steps_goal_achieved': '🎉 Goal Achieved! Great job!',
    'steps_percent_goal': '{percent}% of daily goal',
    'steps_permission_needed': 'Permission needed',
    'steps_initializing': 'Initializing...',
    'steps_walking': 'Walking',
    'steps_idle': 'Idle',
    'steps_tracking': 'Tracking',
    'label_kcal': 'kcal',
    'label_km': 'km',
    'label_min': 'min',
    'label_exercises': 'Exercises',
    'label_water': 'Water',
    'label_glasses': 'glasses',
    'common_ok': 'OK',

    // ==========================================
    // CALORIES EXTRA
    // ==========================================
    'calories_today': 'Today',
    'calories_yesterday': 'Yesterday',
    'meal_breakfast': '🍳 Breakfast',
    'meal_lunch': '🍲 Lunch',
    'meal_dinner': '🍛 Dinner',
    'meal_snacks': '🍪 Snacks',
    'calories_save_template': 'Save Meal Template 💾',
    'calories_save_meal': 'Save Meal',
    'calories_goals_title': 'Nutrition Goals 🎯',
    'calories_goal_calories': 'Calories Goal',
    'calories_goal_protein': 'Protein Goal',
    'calories_goal_carbs': 'Carbs Goal',
    'calories_goal_fats': 'Fats Goal',
    'calories_goal_water': 'Water Goal',
    'calories_custom_entry': 'Custom Food Entry ✍️',
    'calories_edit_food': 'Edit Food ✏️',
    'calories_custom_hint':
        'This is a fallback option. For a better experience use Search Food.',
    'calories_food_name': 'Food Name',
    'calories_quantity': 'Quantity / Serving',
    'calories_add_food': 'Add Food',
    'calories_update_food': 'Update Food',
    'calories_template_name_hint': 'e.g. My Breakfast',
    'lang_desc_english': 'Everything in English',
    'lang_desc_urdu': 'Roman Urdu mein',

    // ==========================================
    // MUSCLE GROUPS (display)
    // ==========================================
    'muscle_chest': 'Chest',
    'muscle_back': 'Back',
    'muscle_legs': 'Legs',
    'muscle_arms': 'Arms',
    'muscle_shoulders': 'Shoulders',
    'muscle_biceps': 'Biceps',
    'muscle_triceps': 'Triceps',
    'muscle_core': 'Core',
    'muscle_cardio': 'Cardio',

    'shell_clear_chat': 'Clear Chat',
    // l10n-r1a
    'field_full_name': 'Full Name',
    'progress_weekdays_short': 'MON,TUE,WED,THU,FRI,SAT,SUN',
    'progress_weight_since': '{arrow} {kg} kg since {date}',
    'signup_confirm_required': 'Please confirm your password.',
    'signup_passwords_mismatch': 'Passwords do not match.',
    'signup_accept_terms': 'Please accept the Terms & Conditions.',
    'signup_password_hint': 'Password (8+ chars, A-Z, 0-9, @#)',
    'signup_confirm_password_hint': 'Confirm Password',
    'signup_terms_of_service': 'Terms of Service',
    'signup_and': ' and ',
    'signup_privacy_policy': 'Privacy Policy',
    'signup_terms_suffix': '',
    // l10n-r1b
    'profile_details': 'Details',
    'profile_gfit_health_connect': 'Health Connect Available',
    'profile_gfit_activity_permission': 'Activity Permission',
    'profile_gfit_authorized': 'Google Fit Authorized',
    'profile_gfit_data_syncing': 'Data Syncing',
    'profile_gfit_status_connected': 'Connected & syncing',
    'profile_gfit_status_connected_no_data': 'Connected · walk to see data',
    'profile_gfit_status_connecting': 'Connecting...',
    'profile_gfit_status_not_authorized': 'Authorization required',
    'profile_gfit_status_permission_denied': 'Permission denied',
    'profile_gfit_status_unavailable': 'Health Connect not installed',
    'profile_gfit_status_disconnected': 'Not connected',
    'profile_gfit_status_error': 'Something went wrong',
    'profile_confirm_password': 'Confirm password',
    'profile_enter_password': 'Enter your password',
    'profile_confirm': 'Confirm',
    'profile_verification_failed': 'Verification failed. Please try again.',
    // l10n-r1c
    'profile_height_cm': 'Height (cm)',
    'profile_age': 'Age',
    'profile_calories_kcal': 'Calories (kcal)',
    'profile_protein_g': 'Protein (g)',
    'goal_stay_fit': 'Stay Fit',
    'goal_gain_strength': 'Gain Strength',
    // l10n-r2a
    'calories_kcal_left': '{n} kcal left',
    'calories_kcal_over': '{n} kcal over',
    'calories_food_fallback': 'Food',
    // l10n-r2b
    'dashboard_meal_pick_title': 'Add to which meal? 🍽️',
    'dashboard_coach_hint': 'Ask your coach anything',
    // l10n-r3b
    'library_body_mixed': 'Mixed',
    'library_more_exercises': '+{count} more exercises',
    'library_selected_count': '{count} selected exercises',
    // l10n-r3c
    'onboarding_save_error': 'Something went wrong: {error}',
    // l10n-r3a
    'workout_detail_sets_completed': '{count} sets completed',
    // l10n-r4a
    'ai_chat_empty': 'Write something first! 😄',
    'ai_not_configured': '❌ AI service is not set up. Try again later.',
    'ai_msg_too_long': 'Keep your message shorter, 500 characters max! ✂️',
    'ai_no_response': 'No response received, please try again.',
    'ai_image_too_large': 'Image Too Large',
    'ai_image_too_large_tip':
        'The photo must be under 10MB. Compress it and try again.',
    'ai_analysis_failed_tip':
        'Could not analyze. Enter it manually or take a clearer photo.',
    // l10n-r4b
    'step_err_no_health_connect':
        'Health Connect app is not installed on this device',
    'step_err_no_permission': 'Activity Recognition permission not granted',
    'step_err_not_authorized':
        'Google Fit is not authorized. Tap Connect to sign in.',
    'step_err_no_data': 'Connected but no step data yet. Walk a few steps!',
    'step_err_check_failed': 'Error checking status: {error}',
    // l10n-r5a
    'snackbar_title_success': 'Done!',
    'snackbar_title_error': 'Something went wrong',
    'snackbar_title_warning': 'Heads up',
    'snackbar_title_info': 'Note',
    'snackbar_friendly_error':
        'That didn\'t work. Please try again, everything is safe.',
    // l10n-r5b
    'saved_meals_more_items': '+{count} more items',
    'saved_meal_type_breakfast': 'Breakfast',
    'saved_meal_type_lunch': 'Lunch',
    'saved_meal_type_dinner': 'Dinner',
    'saved_meal_type_snacks': 'Snacks',
    'food_cat_breakfast': 'Breakfast',
    'food_cat_daily_meals': 'Daily Meals',
    'food_cat_dairy': 'Dairy',
    'food_cat_desi_dishes': 'Desi Dishes',
    'food_cat_drinks': 'Drinks',
    'food_cat_fruits': 'Fruits',
    'food_cat_legumes': 'Legumes',
    'food_cat_protein': 'Protein',
    'food_cat_snacks': 'Snacks',
    'food_cat_staples': 'Staples',
    'food_cat_vegetables': 'Vegetables',
    // l10n-r5c
    'chat_msg_workout': 'Give me the best workout plan for today',
    'chat_msg_diet': 'Make me a diet plan',
    'chat_msg_motivate': 'Motivate me!',
    'chat_msg_weight_loss': 'Give me weight loss tips',
    'chat_msg_muscle_gain': 'How do I build muscle?',
    'chat_msg_hydration': 'How much water should I drink?',
    'challenges_badge_unlocked': '✅ Unlocked!',
    // l10n-r5d
    'off_unknown_product': 'Unknown Product',
    'off_per_100g': 'per 100g',
    'off_serving_per_100g': '{size} (per 100g values)',
    'off_nutri_good': 'Nutri-Score: {grade} — a good choice!',
    'off_nutri_bad': 'Nutri-Score: {grade} — eat less, or find an alternative.',
    'off_nutri_na': 'Nutri-Score is not available for this product.',

    // ==========================================
    // PRO PAYWALL v2
    // ==========================================
    'pro_h1': "AI coach builds today's workout from your last 14 days",
    'pro_h2': 'Full-day desi meal plan with macros',
    'pro_h3': 'Next weight and reps suggested for every exercise',
    'pro_h4': 'Your progress report every Sunday',
    'pro_h5': 'Muscle-wise volume and strength trends',
    'pro_h6': 'Full achievements and a weekly streak freeze',
    'pro_more_features':
        'And more: 15 daily meal scans, unlimited AI coach, no ads.',
    'pro_unavailable_offerings':
        'Pro is not available right now. Please try again later.',
    'pro_network_error':
        'Could not connect to Google Play. Check your internet and retry.',
    'pro_retry': 'Retry',
    'pro_save_badge': 'Save {percent}%',
    'pro_trial_badge': '{count}-day free trial',
    'pro_trial_badge_short': 'Free trial',
    'pro_trial_then_price': '{count}-day free trial, then {price} {period}',
    'pro_trial_then_price_short': 'Free trial, then {price} {period}',
    'pro_renew_note':
        'Auto-renews until canceled · Cancel anytime in Google Play',
    'pro_restore_offline':
        'Could not reach Google Play. Check your internet and try again.',
    'pro_connect_failed':
        'Google Play is not connected yet. Check your internet and tap Retry.',
    'pro_err_declined': 'Payment was declined. Try another payment method.',
    'pro_err_already_owned':
        'This Google account already has Pro. Use Restore purchases.',
    'pro_err_billing':
        'Google Play billing is not available on this device. Update Play Store and try again.',
    'pro_err_generic': 'Purchase could not be completed. Please try again.',
    'pro_billing_issue':
        'Payment failed. Update your card in Google Play to keep Pro active.',
    'profile_manage_subscription': 'Manage subscription',
    'pro_terms_link': 'Terms of Service',
    'pro_privacy_link': 'Privacy Policy',
    'pro_and': ' and ',
    'pro_manage': 'Manage subscription',
    'pro_plan_name': 'Current plan',
    'pro_renews_on': 'Renews on {date}',
    'pro_expires_on': 'Ends on {date}',
    'pro_plan_monthly_price': 'Monthly · {price}',
    'pro_plan_yearly_price': 'Yearly · {price}',
    'pro_plan_price': '{price} / period',
    'pro_price_missing': 'Price unavailable',
    'profile_pro_renew': 'Renews {date}',
    'profile_pro_expires': 'Ends {date}',
    'profile_pro_free_prices': 'Monthly {monthly} · Yearly {yearly}',

    // ==========================================
    // QUOTA CHIPS
    // ==========================================
    'chat_go_pro': 'Go Pro',
    'quota_left_scans': '{left}/{limit} scans left today',
    'quota_left_chat': '{left}/{limit} messages left today',
    'quota_unlimited_chat': 'Unlimited messages',

    // ==========================================
    // ACHIEVEMENTS / BADGES
    // ==========================================
    'badges_title': 'Achievements',
    'badges_sub': 'Unlock badges as you train, log and stay consistent.',
    'badges_progress': '{current}/{target}',
    'badges_unlocked': 'Unlocked',
    'badges_pro_only': 'Pro',
    'badges_unlock_title': 'Badge unlocked!',
    'badges_unlock_push_title': 'Badge unlocked 🎉',
    'badges_unlock_push_body': '{badge} — keep going!',
    'badges_empty': 'Start a workout or log a meal to unlock your first badge.',
    'badges_streak_freeze': 'Weekly streak freeze',
    'badges_streak_freeze_sub': 'Protect one missed day this week.',
    'badges_streak_freeze_used': 'Used this week',
    'badges_streak_freeze_ready': 'Available now',
    'badges_streak_freeze_saved': 'Streak freeze saved for this week.',
    'badges_streak_freeze_pro': 'Streak freeze is a Pro feature.',
    'workout_new_pr': 'New PR!',
    'workout_heavy_lift': 'Heavy lift — 85% of your best',
    'workout_est_1rm': 'Est. 1RM {value} kg',
    'badge_first_workout_title': 'First Rep',
    'badge_first_workout_desc': 'Finish your first workout.',
    'badge_workout_10_title': 'Regular',
    'badge_workout_10_desc': 'Finish 10 workouts.',
    'badge_workout_50_title': 'Gym Rat',
    'badge_workout_50_desc': 'Finish 50 workouts.',
    'badge_streak_3_title': 'Three in a Row',
    'badge_streak_3_desc': 'Train 3 days in a row.',
    'badge_streak_7_title': 'Week Warrior',
    'badge_streak_7_desc': 'Train 7 days in a row.',
    'badge_streak_30_title': 'Iron Month',
    'badge_streak_30_desc': 'Train 30 days in a row.',
    'badge_first_scan_title': 'First Scan',
    'badge_first_scan_desc': 'Scan your first meal.',
    'badge_scan_25_title': 'Food Detective',
    'badge_scan_25_desc': 'Scan 25 meals.',
    'badge_scan_100_title': 'Macro Master',
    'badge_scan_100_desc': 'Scan 100 meals.',
    'badge_water_7_title': 'Hydrated',
    'badge_water_7_desc': 'Hit your water goal on 7 days.',
    'badge_protein_7_title': 'Protein Pro',
    'badge_protein_7_desc': 'Hit your protein goal on 7 days.',
    'badge_protein_100_title': 'Protein Machine',
    'badge_protein_100_desc': 'Hit your protein goal on 100 days.',
    'badge_steps_7_title': 'On the Move',
    'badge_steps_7_desc': 'Hit your step goal on 7 days.',
    'badge_pr_first_title': 'Personal Best',
    'badge_pr_first_desc': 'Set your first weight PR.',
    'badge_pr_10_title': 'PR Hunter',
    'badge_pr_10_desc': 'Set 10 PRs.',
    'badge_heavy_first_title': 'Heavy Lifter',
    'badge_heavy_first_desc': 'Lift 85% of your best estimated 1RM.',
    'badge_perfect_week_title': 'Perfect Week',
    'badge_perfect_week_desc': 'Hit every daily goal 7 days in a row.',
    'badge_volume_100k_title': '100 Tonnes',
    'badge_volume_100k_desc': 'Move 100,000 kg of total volume.',
    'badge_consistency_12w_title': 'Three Months Strong',
    'badge_consistency_12w_desc': 'Train 3+ days a week for 12 weeks.',

    // ==========================================
    // SMART WORKOUT COACH
    // ==========================================
    'coach_title': "Today's Coach",
    'coach_sub': 'Built from your last 14 days of training.',
    'coach_build': "Build today's workout",
    'coach_rebuild': 'Regenerate',
    'coach_free_used': 'AI coach workouts are part of Pro.',
    'coach_limit_title': 'Coach limit reached',
    'coach_limit_body':
        'Pro gives you 3 AI coach workouts every day plus regenerate.',
    'ai_quota_body':
        'You have used your AI limit. It resets on {time}. Nothing extra was charged.',
    'coach_pro_title': 'Smart Workout Coach is Pro',
    'coach_pro_body':
        '3 coach workouts a day, built from your last 14 days of training.',
    'coach_error':
        "Could not build a workout right now. Nothing was taken from your limit — try again.",
    'coach_no_history':
        'Log a few workouts first so the coach knows your level.',
    'coach_sets_reps': '{sets} × {reps}',
    'coach_next_set': 'Next: {weight} kg × {reps}',
    'coach_hold': 'Repeat last weight',
    'coach_deload_title': 'Deload alert',
    'coach_deload_body':
        '{exercise} has dropped for {sessions} sessions. Ease off about 10% this week.',
    'coach_last_session': 'Last: {weight} kg × {reps}',
    'coach_no_ai': 'AI is offline — showing your plan without new suggestions.',
    'coach_start': 'Start this workout',
    'coach_rest_day': 'Rest day — recovery is part of the plan.',
    'coach_free_week_note': 'Pro: AI coach workouts',
    'coach_progress_title': 'Progressive overload',
    'coach_recent': 'Recent training',
    'coach_trained': 'Trained: {muscles}',

    // ==========================================
    // FULL-DAY MEAL PLAN
    // ==========================================
    'meal_plan_title': 'Full-day meal plan',
    'meal_plan_sub': 'Desi meals matched to your calories and macros.',
    'meal_plan_build': "Build today's plan",
    'meal_plan_rebuild': 'New plan',
    'meal_plan_swap': 'Swap',
    'meal_plan_swap_done': 'Meal swapped.',
    'meal_plan_limit_title': 'Meal plan limit reached',
    'meal_plan_limit_body':
        'Pro includes 2 fresh meal plans a day plus meal swaps.',
    'meal_plan_pro_title': 'Full-day meal plan is Pro',
    'meal_plan_pro_body':
        '2 generations a day, real desi meals, plus meal swaps.',
    'meal_plan_free_sample': 'Free sample plan',
    'meal_plan_error':
        'Could not build the plan right now. Try again — nothing was used.',
    'meal_plan_empty': 'No plan yet for today.',
    'meal_plan_total': '{calories} kcal · {protein}g protein',
    'meal_plan_add': 'Add to today',
    'meal_plan_added': "Plan added to today's meals.",
    'meal_plan_added_partial': "Added what fits today's log.",
    'meal_plan_breakfast': 'Breakfast',
    'meal_plan_lunch': 'Lunch',
    'meal_plan_dinner': 'Dinner',
    'meal_plan_snacks': 'Snacks',
    'meal_plan_calories_short': 'kcal',
    'meal_plan_no_meals': 'No meals in this slot.',
    'meal_gap_title': 'Close the gap',
    'meal_gap_protein': 'Protein is {grams} g short — add {food}.',
    'meal_gap_calories': 'You are {grams} kcal short — {food} fits.',
    'meal_gap_carbs': 'Carbs are {grams} g short — try {food}.',
    'meal_gap_fats': 'Fats are {grams} g short — add {food}.',
    'meal_gap_done': 'All macros on track. Nice.',
    'meal_gap_pro_only': 'Nutrient-gap hints are Pro.',
    'meal_notif_title': 'Meal reminders',
    'meal_notif_sub_free':
        'Fixed times: breakfast 9:00, lunch 13:30, dinner 20:00.',
    'meal_notif_sub_pro': 'Set your own times and quiet hours.',
    'meal_notif_on': 'Meal reminders on',
    'meal_notif_off': 'Meal reminders off',
    'meal_notif_body_breakfast': "Breakfast time — check today's plan.",
    'meal_notif_body_lunch': "Lunch time — check today's plan.",
    'meal_notif_body_dinner': "Dinner time — check today's plan.",
    'meal_push_channel': 'Meal reminders',
    'meal_push_channel_desc': 'Breakfast, lunch and dinner reminders',
    'meal_notif_custom_pro': 'Custom times and quiet hours are Pro.',
    'meal_notif_quiet_start': 'Quiet from',
    'meal_notif_quiet_end': 'Quiet until',
    'meal_notif_saved': 'Meal reminder times saved.',

    // ==========================================
    // WEEKLY REPORT + ADVANCED STATS
    // ==========================================
    'report_title': 'Weekly report',
    'report_sub': 'Your week at a glance.',
    'report_week': 'Week of {date}',
    'report_workouts': 'Workouts',
    'report_volume': 'Volume',
    'report_nutrition': 'Nutrition adherence',
    'report_suggestion': 'Next week',
    'report_generate': "Generate this week's report",
    'report_pro_title': 'Weekly AI report is Pro',
    'report_pro_body':
        'A Sunday report with volume, adherence and one focus for next week.',
    'report_empty': 'No training logged this week yet.',
    'report_nutrition_day': '{calories} kcal · {protein}g protein',
    'report_adherence': '{percent}% of days on target',
    'report_kg': 'kg',
    'report_sunday_note': 'Reports arrive every Sunday evening.',
    'stats_title': 'Advanced stats',
    'stats_sub': 'Volume, strength and body weight.',
    'stats_muscle_volume': 'Weekly volume by muscle group',
    'stats_strength': 'Strength trend per lift',
    'stats_bodyweight': 'Body-weight trend',
    'stats_no_data': 'Not enough data yet.',
    'stats_pro_teaser': 'Muscle-wise volume and strength trends are Pro.',
    'stats_this_week': 'This week',
    'stats_last_week': 'Last week',
    'stats_kg': 'kg',
    'stats_sets': 'sets',
    'stats_best': 'Best {value} kg',
    'push_report_title': 'Your weekly report is ready',
    'push_report_body': "See your workouts, volume and next week's focus.",
    'push_report_channel': 'Weekly report',
    'push_report_channel_desc': 'Every Sunday evening',
  };

  static const Map<String, String> _ur = {
    // ==========================================
    // LANGUAGE SELECTION
    // ==========================================
    'language_select_title': 'Apni Zaban Chuno',
    'language_english': 'English',
    'language_urdu': 'Roman Urdu',

    // ==========================================
    // WELCOME INTRO (naya user, onboarding se pehle sirf ek dafa)
    // ==========================================
    'welcome_intro_tagline': 'Aapka AI-powered fitness saathi',
    'welcome_back_generic': 'Wapis khush aamdeed!',
    'welcome_intro_greeting': 'Khush amdeed, {name} 👋',
    'welcome_intro_subtitle':
        'Chalein zara dekhtay hain FitGenie aapke liye kya kar sakta hai.',
    'welcome_feature_ai_title': 'AI Coach',
    'welcome_feature_ai_sub': 'Jab bhi chahein, personalized fitness advice.',
    'welcome_feature_workouts_title': 'Guided Workouts',
    'welcome_feature_workouts_sub':
        'Animated exercise demos ke sath workout karein.',
    'welcome_feature_nutrition_title': 'Nutrition Tracking',
    'welcome_feature_nutrition_sub':
        'Meals log karein aur calorie/protein goals hit karein.',
    'welcome_feature_progress_title': 'Progress Charts',
    'welcome_feature_progress_sub':
        'Apna weight, workouts aur streaks time ke sath dekhein.',
    'welcome_get_started': 'Shuru Karein',

    // ==========================================
    // ONBOARDING
    // ==========================================
    'onboarding_welcome': 'Salam {name} 👋',
    'onboarding_subtitle': "Chalo tumhara FitGenie personalize karte hain",
    'onboarding_gender': 'Tumhara gender kya hai?',
    'onboarding_gender_sub':
        'Isse hum tumhare calorie aur nutrition goals sahi calculate karte hain.',
    'onboarding_age': 'Tumhari age kitni hai?',
    'onboarding_age_sub': 'Slider ghuma ke apni age set karo.',
    'onboarding_height': 'Height aur weight batao',
    'onboarding_height_sub': 'Yeh tumhare daily targets ki bunyad hai.',
    'onboarding_level': 'Fitness level kya hai?',
    'onboarding_level_sub': 'Isse workouts tumhari level ke hisab se milenge.',
    'onboarding_goal': 'Tumhara main goal kya hai?',
    'onboarding_goal_sub':
        'Hum isi ke hisab se calorie aur macro targets set karenge.',
    'onboarding_next': 'Agla',
    'onboarding_start': 'Shuru Karo 🚀',
    'onboarding_back': 'Peeche',

    // ==========================================
    // LOGIN
    // ==========================================
    'login_error': 'Kuch gadbad ho gayi. Dobara try karo.',
    'login_success': 'Wapas khush aamdeed! 🎉',
    'login_welcome': 'Wapas khush aamdeed',
    'login_email_hint': 'Email Address',
    'login_password_hint': 'Password',
    'login_button': 'Sign In karein',
    'login_google': 'Google se continue karo',
    'login_forgot': 'Password bhool gaye?',
    'login_remember': 'Mujhe yaad rakho',
    'login_signup': "Account nahi hai?",
    'login_signup_free': 'Free sign up karo',
    'login_tagline': 'Apni fitness journey transform karo',
    'login_or': 'YA',
    'login_terms_prefix': 'Main ',
    'login_terms_link': 'Terms of Service & Privacy Policy',
    'login_terms_suffix': ' se agree karta hoon.',
    'login_terms_required':
        'Aage badhne ke liye Terms & Privacy Policy accept karo.',
    'login_email_required': 'Email daal bhai',
    'login_password_required': 'Password daal bhai',
    'login_generic_error': 'Kuch gadbad ho gayi. Internet check kar.',
    'login_google_error': 'Google Sign-in mein error aaya.',
    'login_link_error': 'Link nahi khul saka.',
    'login_reset_instructions':
        'Apna email address daalo, hum tumhe password reset karne ka link bhej denge.',
    'login_reset_failed': 'Reset email bhejne mein masla hua',

    // ==========================================
    // AUTH
    // ==========================================
    'signup_title': 'Account Banayein',
    'signup_subtitle': 'Aaj hi apni fitness journey shuru karo',
    'signup_button': 'Account Banayein',
    'signup_have_account': 'Pehle se account hai?',
    'signup_sign_in': 'Sign In',
    'signup_google_hint': 'Google use karna hai? Login page se sign in karo.',
    'calories_which_meal': 'Kis meal mein add karein? 🍽️',
    'calories_save_template_desc': 'Current {mealType} ko saved meal bana do.',
    'onboarding_years_suffix': 'saal',
    'profile_live_label': 'LIVE',
    'auth_verify_email': 'Email Verify Karo!',
    'auth_verify_sub':
        'Email pe verification link bheja hai. Verify karo phir login karo.',
    'auth_check_again': 'Check karo',
    'auth_logout': 'Logout',

    // ==========================================
    // CHAT / AI COACH
    // ==========================================
    'chat_welcome':
        "👋 Hey {name}!\n\n🤖 Main hoon **FitGenie** — tera personal AI Fitness Coach!\n\n━━━━━━━━━━━━━━━━━━━━━━━━\n\n🎯 **Main help kar sakta hun:**\n\n💪 **Workouts**\n   Muscle-specific exercises & plans\n\n🍽️ **Nutrition**  \n   Diet plans & calorie guidance\n\n🔥 **Motivation**\n   Daily inspiration & tips\n\n📊 **Progress**\n   Track & improve karne mein\n\n━━━━━━━━━━━━━━━━━━━━━━━━\n\nNeeche quick buttons use karo ya type karo!\n\n**Let's get started! 🚀**",
    'chat_error':
        '❌ **Oops! Kuch gadbad ho gayi.**\n\nDobara try karo ya internet check karo.\n\n💡 Tip: Neeche quick buttons bhi try kar sakte ho!',
    'chat_clear_title': 'Chat Clear Karo?',
    'chat_clear_sub':
        'Saari messages delete ho jayengi. Ye action undo nahi hoga.',
    'chat_clear': 'Clear karein',
    'chat_cancel': 'Cancel karein',
    'ad_chat_limit_title': 'Daily limit khatam',
    'ad_chat_limit_body':
        'Aaj ke free messages khatam ho gaye. Ek chhota ad dekho aur {count} aur messages pao.',
    'ad_scan_title': 'Scan ke liye ad dekho',
    'ad_scan_body':
        'Meal scan ek chhote ad ke saath free hai. Jari rakhne ke liye ad dekho.',
    'ad_watch': 'Ad dekho',
    'ad_not_completed': 'Ad poora nahi hua.',
    'chat_about_title': 'FitGenie AI Coach',
    'chat_about_powered': 'AI se powered',
    'chat_about_features': '🎯 Features:',
    'chat_about_workouts': '• Personalized workout plans',
    'chat_about_nutrition': '• Diet aur nutrition advice',
    'chat_about_motivation': '• Motivation aur tips',
    'chat_about_progress': '• Progress tracking mein madad',
    'chat_about_data':
        '💡 Aapka data responses personalize karne ke liye use hota hai.',
    'chat_got_it': 'Samajh gaya!',
    'chat_online': 'Online • Madad ke liye tayyar',
    'chat_thinking': 'Soch raha hai...',
    'chat_placeholder': 'Fitness ke baare mein kuch poocho...',
    'chat_send': 'Send karein',
    'chat_typing': 'FitGenie soch raha hai...',
    'chat_workout': 'Workout',
    'chat_diet': 'Diet Plan',
    'chat_motivate': 'Motivate karein',
    'chat_weight_loss': 'Weight Loss',
    'chat_muscle_gain': 'Muscle Gain',
    'chat_hydration': 'Hydration',
    'chat_recovery': 'Recovery',

    // ==========================================
    // SNACKBARS
    // ==========================================
    'snackbar_added': 'Add ho gaya! ✅',
    'snackbar_deleted': 'Delete ho gaya! 🗑️',
    'snackbar_saved': 'Save ho gaya! 💾',
    'snackbar_error': 'Kuch gadbad ho gayi. Dobara try karo.',
    'snackbar_offline': 'Aap offline hain. Changes online sync ho jayenge.',

    // ==========================================
    // CALORIES SCREEN
    // ==========================================
    'calories_title': 'Nutrition 🍽️',
    'calories_sub': 'Meals, macros aur water track karo',
    'calories_summary': 'Aaj Ka Khulasa',
    'calories_water': 'Water Tracker',
    'calories_search': 'Khana Talash Karein',
    'calories_saved': 'Saved Meals',
    'calories_scan': 'Meal Scan Karein',
    'calories_goals': 'Goals',
    'calories_empty': 'Abhi koi item nahi hai',
    'calories_custom': 'Custom manual entry',
    'calories_recent': 'Recent Foods',
    'calories_load_failed': 'Load nahi hua: {error}',
    'calories_added_success': '{name} add ho gaya ✅',
    'calories_scanned_success': '{name} scan ho kar add ho gaya ✅',
    'calories_meal_empty_error': 'Is meal mein abhi koi item nahi hai',
    'calories_template_saved': '{name} library mein save ho gaya ✅',
    'calories_food_name_required': 'Food ka naam zaroori hai',

    // ==========================================
    // DASHBOARD SCREEN
    // ==========================================
    'dashboard_greeting_morning': 'Subh Bakhair',
    'dashboard_greeting_afternoon': 'Dopehar Bakhair',
    'dashboard_greeting_evening': 'Sham Bakhair',
    'dashboard_greeting_night': 'Shab Bakhair',
    'dashboard_quick_actions': 'Quick Actions',
    'dashboard_step_counter': 'Step Counter',
    'dashboard_calories_burned': 'Calories Burn Hui',
    'dashboard_daily_goals': 'Daily Goals',
    'dashboard_weekly_activity': 'Weekly Activity',
    'dashboard_quick_log': 'Quick Log',
    'dashboard_workouts': 'Workouts',
    'dashboard_nutrition': 'Nutrition',
    'dashboard_ai_coach': 'AI Coach',
    'dashboard_progress': 'Progress',
    'dashboard_challenges': 'Challenges',
    'dashboard_scan_meal': 'Meal Scan Karein',
    'dashboard_goal_achieved': 'Goal achieve ho gaya!',
    'dashboard_steps_to_go': '{count} steps baaki hain',
    'dashboard_protein_intake': 'Protein Intake',
    'dashboard_water_glasses': 'Paani (glasses)',
    'dashboard_active_minutes': 'Active Minutes',
    'dashboard_calories_intake': 'Calories Intake',
    'dashboard_steps_added': '{count} steps add ho gaye! 🎉',
    'dashboard_water_added': '+{count} glass paani add ho gaya! 💧',
    'dashboard_minutes_added': '{count} active minutes add ho gaye! ⚡',
    'dashboard_coming_soon': 'Jald Aa Raha Hai',
    'dashboard_scanner_soon':
        'Meal Scanner ek Premium feature banega — jald hi available hoga!',
    'dashboard_add_steps': 'Steps Add Karo',
    'dashboard_add_water': 'Paani Add Karo',
    'dashboard_add_active_minutes': 'Active Minutes Add Karo',
    'dashboard_enter_steps': 'Steps likho',
    'dashboard_enter_minutes': 'Minutes likho',
    'dashboard_current_water': 'Abhi: {current} / {goal} glasses',

    // ==========================================
    // WORKOUT SCREEN
    // ==========================================
    'workout_title': 'Workout',
    'workout_sub': 'Apna training style chuno 💪',
    'workout_quick': 'Quick Start',
    'workout_muscle': 'Muscle Groups',
    'workout_plans': 'Workout Plans',
    'workout_full': 'Full Body Workout',
    'workout_library': 'My Library',
    'workout_recent': 'Recent Workouts',
    'workout_loading': 'AI workout generate kar raha hai... 🤖',
    'workout_start': 'Workout Shuru Karo',
    'workout_finish': 'Workout Khatam Karo',
    'workout_log': 'Set Log Karo',
    'workout_complete': '🎉 Workout Mukammal!',
    'workout_rest': 'Rest Day 😴',
    'workout_ai_generating': 'AI workout generate kar raha hai... 🤖',
    'workout_wait': 'Thoda wait karo',
    'workout_started': 'Workout start ho gaya! 🔥',
    'workout_sets_logged': '{count} sets log ho gaye! 💪',
    'workout_select_exercise': 'Pehle Exercise Chuno',
    'workout_save_sets': '{count} Sets Save Karo ✓',
    'workout_exit_confirm': 'Workout Chhorna Hai?',
    'workout_exit_sub': 'Save ya discard karo progress?',
    'workout_discard': 'Discard Karein',
    'workout_save_exit': 'Save Karke Nikalein',
    'workout_ai_plan': 'AI Ka Tajweez Kiya Plan',
    'workout_no_sets': 'Abhi koi set log nahi hua',
    'workout_tap_to_log': 'Tap + karo set log karne ke liye 💪',
    'workout_details': 'Details →',

    'workout_injury_warning':
        'Galat form se exercise karne se chot lag sakti hai. Shuru karne se pehle fitness professional se mashwara karo.',

    // ==========================================
    // LIBRARY SCREEN
    // ==========================================
    'library_title': 'My Library 📚',
    'library_sub': 'Custom workout library',
    'library_empty': 'Abhi tak koi custom workout nahi',
    'library_empty_sub': 'Apna khud ka workout banao.',
    'library_create': 'Workout Banayein',
    'library_create_first': 'Pehla Workout Banayein',
    'library_delete_confirm': 'Workout Delete Karo?',
    'library_delete_sub': 'Yeh custom workout permanently delete ho jayega.',
    'library_delete_success': 'Workout delete ho gaya 🗑️',
    'library_edit': 'Workout Edit Karein ✏️',
    'library_start': 'Shuru Karein',
    'library_save': 'SAVE KAREIN',
    'library_name_hint': 'Workout ka naam masalan My Chest Routine',
    'library_search_hint': 'Exercises search karo...',
    'library_selected': 'Chuni Gayi Exercises',
    'library_exercise': 'Exercise',
    'library_config': 'Config',
    'library_planned': 'Planned Exercises',
    'library_logged': 'Logged Sets',
    'library_start_workout': 'Custom Workout Shuru Karo',
    'library_workout_started': 'Custom workout start ho gaya! 🔥',
    'library_workout_complete': '🎉 Workout Mukammal!',
    'library_workout_done': 'Custom workout complete! 💪',
    'library_save_config': 'Config Save Karo',
    'library_create_workout': 'Workout Banayein ➕',
    'library_edit_workout': 'Workout Edit Karein ✏️',
    'library_workout_name_hint': 'Workout ka naam masalan My Chest Routine',
    'library_exit_workout': 'Workout Chhorna Hai?',
    'library_exit_sub': 'Save ya discard karo workout progress?',
    'library_discard': 'Discard Karein',
    'library_save_exit': 'Save Karke Nikalein',
    'library_finish': 'FINISH KAREIN',
    'library_log_set': '🏋️ Set Log Karo',
    'library_select_exercise': 'Exercise Chuno',
    'library_save_sets': 'Sets Save Karo',
    'library_no_sets': 'Abhi koi set log nahi hua',

    // ==========================================
    // SAVED MEALS SCREEN
    // ==========================================
    'saved_title': 'Saved Meals 📚',
    'saved_picker': 'Saved Meal Chuno 📚',
    'saved_empty': 'Abhi tak koi meal save nahi hui',
    'saved_empty_sub': 'Apni meals save karo taake 1 tap mein add ho.',
    'saved_delete_confirm': 'Saved Meal Delete Karo?',
    'saved_delete_sub': '"{name}" delete ho jayega.',
    'saved_delete_success': 'Saved meal delete ho gaya 🗑️',
    'saved_choose': 'Tap karo ye meal add karne ke liye',

    // ==========================================
    // PROFILE SCREEN
    // ==========================================
    'profile_title': 'Profile',
    'profile_edit': 'Profile Edit Karein',
    'profile_stats': 'Body Stats',
    'profile_goals': 'Daily Goals',
    'profile_settings': 'Settings',
    'profile_notifications': 'Notification Settings',
    'profile_about': 'About',
    'profile_delete': 'Account Delete Karein',
    'profile_logout': 'Logout',
    'profile_photo': 'Profile Photo',
    'profile_take': 'Photo Khenchein',
    'profile_gallery': 'Gallery Se Chunein',
    'profile_remove': 'Photo Hataein',
    'profile_language': 'Language',
    'profile_language_sub': 'App ki language change karo',
    'profile_take_sub': 'Camera use karein',
    'profile_gallery_sub': 'Photos se chunein',
    'profile_remove_sub': 'Current photo delete karein',
    'profile_gfit_disconnect_title': 'Google Fit Disconnect Karein?',
    'profile_gfit_disconnect_body':
        'Steps ab sirf phone sensor se track honge. Background step counting band ho jayegi.',
    'profile_gfit_disconnect_action': 'Disconnect Karein',
    'profile_gfit_disconnected': 'Google Fit disconnect ho gaya',
    'profile_version': 'FitGenie v2.0.0',
    'pro_title': 'FitGenie Pro',
    'pro_subtitle': 'Zyada scans, AI coaching aur ads ke baghair app.',
    'pro_feature_scans': 'Rozana zyada meal scans',
    'pro_feature_chat': 'AI coach ke zyada messages',
    'pro_feature_ads': 'FitGenie mein koi ads nahi',
    'pro_feature_programs': 'Premium training programs',
    'pro_choose_plan': 'Apna plan chunein',
    'pro_monthly': 'Mahina',
    'pro_yearly': 'Saalana',
    'pro_continue': 'Jaari rakhein',
    'pro_restore': 'Purchases restore karein',
    'pro_loading': 'Google Play se rabta ho raha hai…',
    'pro_unavailable':
        'Google Play se rabta nahi ho saka. Internet check karke dobara try karein.',
    'pro_pending':
        'Payment process ho rahi hai. Google Play ki tasdeeq ke baad Pro khud active ho jayega.',
    'pro_cancelled': 'Purchase cancel ho gayi.',
    'pro_active': 'Aapki Pro subscription active hai.',
    'pro_no_restore': 'Is account ke liye koi active purchase nahi mili.',
    'pro_terms': 'Payment aapke Google Play account se hoti hai.',
    'pro_restore_done': 'Purchases restore ho gayin.',
    'pro_badge': 'PRO',
    'pro_upgrade_cta': 'Pro lein',
    'pro_active_title': 'Pro active hai',
    'pro_active_sub': 'Is account par saari Pro features khul gayi hain.',
    'pro_per_month': 'har mahine',
    'pro_per_year': 'har saal',
    'pro_not_now': 'Abhi nahi',
    'pro_scan_limit_title': 'Aaj ki scan limit poori ho gayi',
    'pro_scan_limit_body':
        'Free plan mein rozana {count} meal scans milte hain. Pro lein to rozana {proCount} scans, zyada AI coach messages aur koi ads nahi.',
    'pro_scan_limit_pro_body':
        'Aaj ke {count} Pro scans poore ho gaye. Kal scans dobara mil jayenge.',
    'pro_ok': 'Theek hai',
    'profile_pro_title': 'FitGenie Pro',
    'profile_pro_sub_free':
        'Zyada scans, premium programs aur ads ke baghair app ke liye upgrade karein',
    'profile_pro_sub_active': 'Active — FitGenie support karne ka shukriya',
    'profile_customize_reminders': 'Apni reminders customize karein',
    'profile_app_info': 'App ki info aur version',
    'profile_delete_sub': 'Apna account aur data hamesha ke liye delete karein',
    'profile_delete_confirm_title': 'Account Delete Karein',
    'profile_delete_forever': 'Hamesha Ke Liye Delete Karein',
    'profile_deleting': 'Account delete ho raha hai...',
    'profile_fitness_level': 'Fitness Level',
    'profile_goal': 'Goal',
    'profile_edit_body_stats': 'Body Stats Edit Karein',
    'profile_gender': 'Gender',
    'profile_edit_goals': 'Goals Edit Karein',
    'profile_logout_confirm_title': 'Logout',
    'profile_logout_confirm_body': 'Kya aap waqai logout karna chahte hain?',
    'profile_today_steps': 'Aaj Ke Steps',
    'profile_about_version': 'Version 2.0.7\n\nAapka AI Fitness Coach! 💪',

    // ==========================================
    // PROGRESS SCREEN
    // ==========================================
    'progress_title': '📊 Weekly Report',
    'progress_sub': 'Apni fitness journey track karo',
    'progress_workouts': 'Is Hafte Ke Workouts',
    'progress_calories': 'Is Hafte Ki Calories',
    'progress_protein': 'Is Hafte Ka Protein',
    'progress_weight': 'Weight Trend',
    'progress_best': 'Is Hafte Ka Behtareen Din!',
    'progress_insight': 'AI Insights',
    'progress_get': 'Insight Lein',
    'progress_loading': 'Load ho raha hai...',
    'progress_stats': '🏆 Tamam Waqt Ke Stats',
    'progress_total': 'Kul Workouts',
    'progress_streak': 'Current Streak',
    'progress_best_streak': 'Behtareen Streak',
    'progress_weight_logged': 'Weight log ho gaya! 💪',
    'progress_log_weight': 'Weight Log Karo',
    'progress_weight_kg': 'Weight (kg)',
    'progress_cancel': 'Cancel karein',
    'progress_save': 'Save karein',
    'progress_tap_insight': '"Get Insight" tap karo AI analysis ke liye',
    'progress_tap_log': 'Tap + karo naya weight log karne ke liye',
    'progress_today': 'AAJ',
    'progress_avg_calories': 'Average Calories',
    'progress_avg_protein': 'Average Protein',
    'progress_per_day': 'fi din',
    'progress_days': 'din',
    'progress_best_day': 'Is Hafte Ka Behtareen Din!',
    'progress_daily_breakdown': '📋 Roz Ka Tafseeli Jaiza',

    // ==========================================
    // NOTIFICATIONS SCREEN
    // ==========================================
    'notifications_title': 'Notification Settings',
    'notifications_sub': 'Apni reminders customize karo',
    'notifications_saved': '✅ Notification settings save ho gaye!',
    'notifications_error': '❌ Settings save mein error: {error}',
    'notifications_test': '🔔 Test Notification',
    'notifications_test_body': 'Notifications bilkul theek kaam kar rahe hain!',
    'notifications_workout': 'Workout Yaad Dahani',
    'notifications_workout_sub': 'Roz subh workout ki yaad dahani',
    'notifications_water': 'Paani Peene Ki Yaad Dahani',
    'notifications_water_sub': 'Din bhar hydrated raho',
    'notifications_lunch': 'Lunch Ki Yaad Dahani',
    'notifications_lunch_sub': 'Lunch calories log karne ki reminder',
    'notifications_motivation': 'Roz Ki Motivation',
    'notifications_motivation_sub': 'Motivational quotes se inspire ho jao',
    'notifications_evening': 'Sham Ki Yaad Dahani',
    'notifications_evening_sub': 'Daily tracking complete karne ki reminder',
    'notifications_time': '⏰ Waqt',
    'notifications_remind_every': '🔄 Har',
    'notifications_hour': '1 ghante baad yaad dahani',
    'notifications_hours': '{count} ghante',
    'notifications_save': '💾 Settings Save Karo',
    'notifications_test_tooltip': 'Test Notification',

    // ==========================================
    // CHALLENGES SCREEN
    // ==========================================
    'challenges_title': '🎯 Challenges',
    'challenges_daily': 'Roz Ke',
    'challenges_weekly': 'Hafte Ke',
    'challenges_badges': 'Badges',
    'challenges_completed': 'Mukammal',
    'challenges_all': 'Sare challenges mukammal! 🎉',
    'challenges_level': 'Level {level}',
    'challenges_xp': '{xp} XP',
    'challenges_next_level': 'Level {level} ke liye {xp} XP',
    'challenges_unlocked': 'Unlock Ho Gaye ({count})',
    'challenges_locked': 'Lock ({count})',
    'challenges_streak': 'Streak',
    'challenges_workouts': 'Workouts',
    'challenges_badges_count': 'Badges',
    'challenges_weekly_info': 'Is Hafte Ke Challenges',
    'challenges_weekly_reset': 'Har Peer Ko Reset Hota Hai',

    // ==========================================
    // SPLASH SCREEN
    // ==========================================
    'splash_loading': 'Load ho raha hai...',
    'splash_initializing': 'Shuru ho raha hai',
    'splash_tagline': 'Aapka AI Fitness Coach',

    // ==========================================
    // MEAL SCANNER
    // ==========================================
    'scanner_title': '🍽️ Meal Scanner',
    'scanner_hint': 'Khana ki photo lo ya select karo',
    'scanner_camera': 'Camera',
    'scanner_gallery': 'Gallery',
    'scanner_loading': 'AI analyze kar raha hai... 🤖',
    'scanner_error': 'Analysis fail ho gayi: {error}',
    'scanner_add': "Today's Calories mein add karo",
    'scanner_health': 'Sehat Ki Tip',
    'scanner_quantity': 'Quantity',

    'scanner_pick_error': 'Image pick nahi ho payi: {error}',
    'scanner_barcode_not_found':
        'Ye product Open Food Facts database mein nahi mila. Photo se try karo ya manually add karo.',
    'scanner_barcode_error': 'Barcode lookup fail ho gaya. Dobara try karo.',
    'scanner_added': '{food} add ho gaya! (+{calories} cal)',
    'scanner_barcode_found': 'Barcode se product mil gaya',
    'scanner_placeholder': 'Khana ki photo lo, ya packet barcode scan karo',
    'scanner_scan_barcode': 'Barcode Scan Karo (packaged food)',
    'scanner_protein': 'Protein',
    'scanner_carbs': 'Carbs',
    'scanner_fat': 'Fat',
    'scanner_fiber': 'Fiber',
    'scanner_kcal': 'kcal',
    'scanner_barcode_title': 'Barcode Scan Karo',
    'scanner_barcode_hint': 'Packet ka barcode frame ke andar rakho',
    'exercise_library_title': 'Exercise Library',
    'exercise_search_hint': 'Exercise search karo...',
    'exercise_all': 'All',
    'exercise_no_results':
        'Is category mein exercises nahi mile. Koi aur category try karo.',
    'exercise_primary_muscles': 'Primary Muscles',
    'exercise_secondary_muscles': 'Secondary Muscles',
    'exercise_equipment': 'Equipment',
    'exercise_how_to': 'Ye Kaise Karein',

    // ==========================================
    // FOOD SEARCH
    // ==========================================
    'food_search_title': 'Khana Talash Karein 🔎',
    'food_search_hint': 'Search karo e.g. anda, roti, daal, biryani...',
    'food_search_empty': 'Koi food nahi mila',
    'food_search_empty_sub': 'Kuch aur try karo jaise anda, roti, daal',
    'food_search_results': '{count} foods mil gaye',
    'food_search_estimated': 'Andazan',
    'food_search_calculated': 'Calculate Ki Gayi Nutrition',
    'food_search_quantity': 'Quantity',
    'food_search_meal_type': 'Meal Ki Qisam',
    'food_search_breakfast': '🍳 Nashta',
    'food_search_lunch': '🍛 Lunch',
    'food_search_dinner': '🍽️ Dinner',
    'food_search_snacks': '🍿 Snacks',
    'food_search_add': 'Meal mein add karo',
    'food_search_all': 'Sab',

    // ==========================================
    // WORKOUT DETAIL SCREEN
    // ==========================================
    'workout_detail_title': 'Workout Tafseelat 🕐',
    'workout_detail_completed': 'Mukammal',
    'workout_detail_active': 'Active',
    'workout_detail_sets': 'sets',
    'workout_detail_volume': 'Volume',
    'workout_detail_calories': 'Calories',
    'workout_detail_planned': '📋 Planned Exercises',
    'workout_detail_performed': '💪 Ki Gayi Exercises',
    'workout_detail_all_sets': '🧾 Tamam Logged Sets',
    'workout_detail_repeat': 'Workout Dobara Karein',
    'workout_detail_no_sets': 'Koi set data mojood nahi',
    'workout_detail_no_logs': 'Koi set logs nahi mile',
    'workout_detail_minutes': 'min',

    // ==========================================
    // WORKOUT PLAN SCREEN
    // ==========================================
    'workout_plan_overview': 'Plan Ka Jaiza',
    'workout_plan_target': 'Target Muscles',
    'workout_plan_exercises': 'Is Plan Ki Exercises',
    'workout_plan_start': 'Ye Workout Shuru Karein',
    'workout_plan_total_sets': 'Kul Sets',
    'workout_plan_minutes': 'Minutes',
    'workout_plan_gifs_on': 'GIFs ON',
    'workout_plan_gifs_off': 'GIFs OFF',
    'workout_plan_rest': '{sec}s aaram',
    'workout_plan_cal_min': '{cal} cal/min',
    'workout_plan_tap_guide': 'Poori guide ke liye tap karein →',

    // ==========================================
    // MUSCLE GROUP EXERCISES
    // ==========================================
    'muscle_exercises_title': '{emoji} {name}',
    'muscle_exercises_count': '{count} Exercises',
    'muscle_exercises_sub': 'animated demos ke sath 🎬',
    'muscle_exercises_gifs_on': 'GIFs ON',
    'muscle_exercises_gifs_off': 'GIFs OFF',
    'muscle_exercises_loading': 'Load ho raha hai...',
    'muscle_exercises_full_guide': 'Poori Guide →',
    'muscle_exercises_how_to': '📝 Kaise Karein',
    'muscle_exercises_tips': '💡 Pro Tips',
    'muscle_exercises_mistakes': '⚠️ Aam Ghaltiyan',
    'muscle_exercises_coming_soon': 'Tafseeli guide jald aa rahi hai!',
    'muscle_exercises_target': 'Target Muscles',
    'muscle_exercises_equipment': 'Equipment',
    'muscle_exercises_tempo': 'Tempo: {tempo}',
    'muscle_exercises_cal_per_min': '{cal} cal/min',
    'muscle_exercises_difficulty': 'Mushkil Darja',

    // ==========================================
    // MISC LABELS (batch 2 fix)
    // ==========================================
    'calories_save_goals': 'Goals Save Karein',
    'workout_choose_exercise': 'Exercise chunein...',
    'label_sets': 'Sets',
    'label_reps': 'Reps',
    'label_reps_time': 'Reps / Waqt',
    'label_weight_kg': 'Weight (kg)',
    'workout_great_job': 'Shabash bhai!',
    'library_sets_logged': '{count} sets log hui',
    'library_duration_min': 'Waqt: {min} min',
    'progress_goal_calories': 'Goal: {value}',
    'progress_goal_protein': 'Goal: {value}g',
    'dashboard_steps_label': 'steps',
    'dashboard_goal_steps': 'Goal: {value}',
    'dashboard_goal_calories': 'Goal: {value}',
    'dashboard_kcal': 'kcal',
    'login_reset_password': 'Password Reset Karein',
    'login_send': 'Bhejein',

    // ==========================================
    // GENERAL / COMMON
    // ==========================================
    'cancel': 'Cancel karein',
    'save': 'Save karein',
    'delete': 'Delete karein',
    'edit': 'Edit karein',
    'close': 'Band karein',
    'done': 'Ho gaya',
    'ok': 'Theek hai',
    'loading': 'Load ho raha hai...',
    'retry': 'Dobara koshish karein',
    'no_data': 'Koi data mojood nahi',
    'search': 'Talash karein...',

    // ==========================================
    // ERRORS
    // ==========================================
    'error_network': 'Network mein masla hai. Apna connection check karein.',
    'error_auth': 'Authentication fail ho gayi. Dobara koshish karein.',
    'error_unknown': 'Kuch gadbad ho gayi. Dobara try karo.',
    'error_empty': 'Baraye meharbani sare fields bharein.',
    'error_invalid_email': 'Sahi email address darj karein.',
    'error_invalid_password':
        'Password kam az kam 8 characters ka hona chahiye.',
    'workout_today': 'Aaj',
    'workout_fallback_type': 'Workout',
    'workout_rest_subtitle': 'Recovery & stretch karo aaj',
    'breathe_in': 'Saans andar lo',
    'breathe_out': 'Saans bahar chhoro',
    'skip': 'Skip',
    'breathing_intro_toggle': 'Breathing intro',
    'workout_ai_subtitle': 'AI aapka workout plan banaye ga',
    'workout_full_desc': 'Ek hi session mein sab muscles cover',
    'workout_my_workout_fallback': 'Mera Workout',
    'workout_view_all': 'Sab Dekhein',
    'workout_recently': 'Abhi Abhi',
    'workout_yesterday': 'Kal',
    'workout_days_ago': '{days} din pehle',
    'workout_plan_fallback':
        'Plan generate nahi ho saka. Khud shuru karein! 💪',
    'workout_set_label': 'Set {current} / {total}',
    'workout_stat_sets': 'Sets',
    'workout_stat_minutes': 'Minutes',
    'library_min_exercise': 'Kam se kam 1 exercise select karo',
    'library_update_success': 'Workout update ho gaya ✅',
    'library_save_success': 'Workout save ho gaya ✅',
    'library_exercise_fallback': 'Exercise',
    'library_reps_hint': 'Misaal: 12 ya 45 sec',
    'library_workout_progress': 'Workout Progress',
    'challenge_daily_calories_title': 'Calorie Goal Poora Karein',
    'challenge_daily_calories_desc': 'Apna daily calorie target poora karein',
    'challenge_daily_protein_title': 'Protein Power',
    'challenge_daily_protein_desc': 'Apna protein goal poora karein',
    'challenge_daily_workout_title': 'Workout Warrior',
    'challenge_daily_workout_desc': 'Kam se kam 1 workout complete karein',
    'challenge_daily_water_title': 'Hydrated Rahein',
    'challenge_daily_water_desc': '{goal} glass paani piyein',
    'challenge_daily_log_title': 'Sab Kuch Track Karein',
    'challenge_daily_log_desc': 'Calories, protein aur water log karein',
    'challenge_weekly_workouts_title': '5 Din Ka Warrior',
    'challenge_weekly_workouts_desc': 'Is hafte 5 workouts complete karein',
    'challenge_weekly_streak_title': 'Consistency King',
    'challenge_weekly_streak_desc': '7 din ki streak barqarar rakhein',
    'challenge_weekly_protein_title': 'Protein Champion',
    'challenge_weekly_protein_desc': '5 din protein goal poora karein',
    'achievement_first_workout_title': 'Pehla Qadam',
    'achievement_first_workout_desc': 'Apna pehla workout complete karein',
    'achievement_workout_10_title': 'Mazboot Ho Rahe Ho',
    'achievement_workout_10_desc': '10 workouts complete karein',
    'achievement_workout_50_title': 'Fitness Freak',
    'achievement_workout_50_desc': '50 workouts complete karein',
    'achievement_workout_100_title': 'Iron Man',
    'achievement_workout_100_desc': '100 workouts complete karein',
    'achievement_streak_3_title': 'Aag Laga Di',
    'achievement_streak_3_desc': '3 din ki streak barqarar rakhein',
    'achievement_streak_7_title': 'Hafte Ka Warrior',
    'achievement_streak_7_desc': '7 din ki streak barqarar rakhein',
    'achievement_streak_30_title': 'Na Rukne Wala',
    'achievement_streak_30_desc': '30 din ki streak barqarar rakhein',
    'achievement_streak_100_title': 'Legend',
    'achievement_streak_100_desc': '100 din ki streak barqarar rakhein',
    'achievement_calories_10000_title': 'Fuel Master',
    'achievement_calories_10000_desc': 'Total 10,000 calories log karein',
    'achievement_calories_100000_title': 'Nutrition Pro',
    'achievement_calories_100000_desc': 'Total 100,000 calories log karein',
    'achievement_protein_1000_title': 'Protein Lover',
    'achievement_protein_1000_desc': '1,000g protein log karein',
    'achievement_protein_10000_title': 'Muscle Builder',
    'achievement_protein_10000_desc': '10,000g protein log karein',
    'achievement_early_bird_title': 'Early Bird',
    'achievement_early_bird_desc': 'Subah 8 baje se pehle nashta log karein',
    'achievement_perfect_day_title': 'Perfect Din',
    'achievement_perfect_day_desc': 'Ek din mein sab daily goals poore karein',
    'challenges_progress_label': 'Progress: {current}/{required}',
    'workout_plan_exercises_label': 'Exercises',
    'dashboard_user_fallback': 'User',
    'dashboard_step_tap_enable': 'Enable karne ke liye tap karein',
    'dashboard_step_initializing': 'Shuru ho raha hai...',
    'dashboard_step_sensor_unavailable': 'Sensor available nahi hai',
    'dashboard_step_googlefit_live': 'Google Fit • Live',
    'dashboard_step_walking_live': 'Chal rahe hain • Live',
    'dashboard_step_idle': 'Idle',
    'dashboard_step_use_real_device': 'Asli device use karein',
    'dashboard_step_sensor_error': 'Sensor mein masla',
    'dashboard_step_tracking': 'Track ho raha hai',
    'dashboard_google_fit': 'Google Fit',
    'dashboard_pedometer': 'Pedometer',
    'dashboard_sync_badge': 'SYNC',
    'dashboard_enable_step_tracking': 'Step Tracking Enable Karein',
    'dashboard_add_steps_manually': 'Steps Manually Add Karein',
    'dashboard_weekday_initials': 'P,M,B,J,J,H,I',
    'dashboard_stat_steps': 'Steps',
    'dashboard_stat_water': 'Water',
    'dashboard_stat_active': 'Active',
    'onboarding_error': 'Kuch masla ho gaya: {error}',
    'onboarding_lang_subtitle':
        'Ye baad mein Settings mein change kar sakte hain',
    'onboarding_lang_en_desc': 'Everything in English',
    'onboarding_lang_ur_desc': 'Roman Urdu mein',
    'onboarding_height_label': 'Qad',
    'onboarding_weight_label': 'Wazn',
    'onboarding_feet_label': 'Feet',
    'onboarding_inches_label': 'Inches',
    'onboarding_level_beginner_desc': 'Abhi shuru kar raha/rahi hoon',
    'onboarding_level_intermediate_desc': 'Kuch mahino se active hoon',
    'onboarding_level_advanced_desc': 'Regular training kar raha/rahi hoon',
    'profile_googlefit_connected': 'Google Fit connect ho gaya!',
    'profile_connection_failed':
        'Connection fail ho gaya. Dobara koshish karein.',
    'profile_generic_error': 'Error: {error}',
    'profile_no_image_selected': 'Koi image select nahi ki gayi',
    'profile_photo_updated': 'Photo update ho gayi!',
    'profile_upload_failed': 'Upload nahi ho saka',
    'profile_photo_removed': 'Photo remove ho gayi',
    'profile_disconnect_googlefit': 'Google Fit Disconnect Karein',
    'profile_connect_googlefit': 'Google Fit Connect Karein',
    'profile_delete_account_warning':
        'Ye aapka account aur TAMAM data hamesha ke liye delete kar dega, jisme shamil hai:\n\n• Workouts & custom plans\n• Nutrition logs & saved meals\n• Profile & goals\n• AI chat history\n\nPro subscription account ke saath cancel NAHI hoti. Pehle Google Play se cancel karein.\n\nYe action wapis NAHI ho sakta.',
    'profile_relogin_required':
        'Please logout karke dobara login karein, phir delete try karein.',
    'profile_delete_account_error':
        'Account delete karne mein error. Dobara koshish karein.',
    'profile_profile_updated': 'Profile update ho gaya!',
    'profile_profile_update_failed': 'Profile update nahi ho saka',
    'profile_stats_updated': 'Stats update ho gaye!',
    'profile_stats_update_failed': 'Stats update nahi ho sake',
    'profile_goals_updated': 'Goals update ho gaye!',
    'profile_goals_update_failed': 'Goals update nahi ho sake',
    'workout_detail_unknown_date': 'Tareekh maloom nahi',
    'food_search_fiber': 'Fiber',
    'calories_field_calories': 'Calories',
    'calories_field_protein': 'Protein',
    'calories_field_carbs': 'Carbs',
    'calories_field_fats': 'Fats',
    'authsvc_enter_password': 'Meherbani karke apna password likhein.',
    'authsvc_pw_min': 'Password kam az kam 8 characters ka hona chahiye.',
    'authsvc_pw_upper':
        'Password mein kam az kam ek bara (uppercase) letter hona chahiye (A-Z).',
    'authsvc_pw_lower':
        'Password mein kam az kam ek chota (lowercase) letter hona chahiye (a-z).',
    'authsvc_pw_number':
        'Password mein kam az kam ek number hona chahiye (0-9).',
    'authsvc_pw_special':
        'Password mein kam az kam ek special character hona chahiye (!@#\$%^&*).',
    'authsvc_enter_name': 'Meherbani karke apna naam likhein.',
    'authsvc_name_short': 'Naam kam az kam 2 characters ka hona chahiye.',
    'authsvc_name_long': 'Naam bohot lamba hai (zyada se zyada 50 characters).',
    'authsvc_too_many_attempts':
        'Bohot zyada koshishein. Meherbani karke {seconds} seconds baad dobara try karein.',
    'authsvc_google_cancelled': 'Google Sign-in cancel ho gaya.',
    'authsvc_welcome_user': 'Khush aamdeed {name}! 🎉',
    'authsvc_google_failed':
        'Google Sign-in nakaam ho gaya. Dobara koshish karein.',
    'authsvc_google_failed_net':
        'Google Sign-in nakaam ho gaya. Apna internet check karein.',
    'authsvc_enter_email': 'Meherbani karke apna email likhein.',
    'authsvc_invalid_email': 'Meherbani karke sahi email address likhein.',
    'authsvc_welcome_back': 'Wapas khush aamdeed! 🎉',
    'authsvc_generic_net': 'Kuch ghalat ho gaya. Apna internet check karein.',
    'authsvc_pw_mismatch': 'Passwords match nahi karte.',
    'authsvc_signup_ok':
        'Account ban gaya! Meherbani karke apna email verify karein. 🎉',
    'authsvc_signup_failed': 'Signup nakaam ho gaya. Dobara koshish karein.',
    'authsvc_reset_sent':
        'Password reset ka link aapke email pe bhej diya gaya hai! 📧',
    'authsvc_generic_retry': 'Kuch ghalat ho gaya. Dobara koshish karein.',
    'authsvc_not_logged_in': 'User login nahi hai.',
    'authsvc_name_updated': 'Naam kamyabi se update ho gaya! ✅',
    'authsvc_name_update_failed':
        'Naam update nahi ho saka. Dobara koshish karein.',
    'authsvc_verify_sent':
        'Verification email bhej di gayi hai. Apna inbox check karein! 📧',
    'authsvc_email_update_failed':
        'Email update nahi ho saka. Dobara koshish karein.',
    'authsvc_pw_updated': 'Password kamyabi se update ho gaya! 🔐',
    'authsvc_pw_update_failed':
        'Password update nahi ho saka. Dobara login karke try karein.',
    'authsvc_deleted': 'Account kamyabi se delete ho gaya.',
    'authsvc_delete_failed':
        'Account delete nahi ho saka. Dobara login karke try karein.',
    'authsvc_err_email_in_use':
        'Ye email pehle se registered hai. Meherbani karke login karein.',
    'authsvc_err_invalid_email': 'Ye email address sahi nahi hai.',
    'authsvc_err_weak_pw':
        'Password bohot kamzor hai. Mazboot password chunein.',
    'authsvc_err_no_user': 'Is email se koi account nahi mila.',
    'authsvc_err_wrong_pw': 'Password ghalat hai. Dobara koshish karein.',
    'authsvc_err_bad_cred':
        'Email ya password ghalat hai. Dobara koshish karein.',
    'authsvc_err_disabled':
        'Ye account disable kar diya gaya hai. Support se rabta karein.',
    'authsvc_err_too_many':
        'Bohot zyada koshishein. Thodi der intezar karke dobara try karein.',
    'authsvc_err_network': 'Network error. Apna internet check karein.',
    'authsvc_err_recent_login':
        'Ye kaam mukammal karne ke liye dobara login karein.',
    'authsvc_err_not_allowed':
        'Ye sign-in tareeqa abhi enable nahi hai. Support se rabta karein.',
    'disclaimer_title': 'Sehat aur Nutrition Disclaimer',
    'disclaimer_body':
        'FitGenie sirf maloomat ke liye aam fitness aur nutrition rehnumai deta hai. Ye medical ya dietary mashwara nahi hai aur kisi professional tashkhees ya ilaaj ka badal nahi hai.\n\nCalorie, macro aur nutrition ka data — jisme AI Meal Scanner ke nataij aur food search ke andaze shamil hain — AI ya database se liye gaye andaze hain aur mukammal tor par durust nahi bhi ho sakte. FitGenie allergen ki maloomat verify nahi karta; agar aapko khane se allergy ya intolerance hai to khane se pehle ingredients khud zaroor check karein.\n\nKoi bhi naya workout ya nutrition program shuru karne se pehle kisi qualified healthcare professional ya registered dietitian se mashwara zaroor karein, khaas tor par agar aapko pehle se koi medical condition ya food allergy hai, ya aap hamila hain.',
    'disclaimer_agree': 'Main samajh gaya/gayi aur agree hoon',
    'disclaimer_banner':
        'Sirf maloomat ke liye. Professional medical ya dietary mashwaray ka badal nahi hai.',
    'push_morning_title': '💪 Subah ke Workout ka Waqt!',
    'push_morning_body': 'Subah bakhair! Workout karne ka waqt ho gaya!',
    'push_workout_channel': 'Workout Reminders',
    'push_workout_channel_desc': 'Rozana workout reminders',
    'push_lunch_title': '🍽️ Apna Lunch Log Karo!',
    'push_lunch_body': 'Lunch ki calories log karna na bhoolein!',
    'push_calorie_channel': 'Calorie Reminders',
    'push_calorie_channel_desc': 'Meals log karne ke reminders',
    'push_motivation_title': '🔥 Rozana Motivation',
    'push_motivation_channel': 'Rozana Motivation',
    'push_motivation_channel_desc': 'Rozana motivational quotes',
    'push_evening_title': '🌙 Shaam ka Check-in',
    'push_evening_body':
        'Raat ka khana log karo aur aaj ki tracking mukammal karo! 📊',
    'push_water_title': '💧 Pani Peete Raho!',
    'push_water_body': 'Ek glass pani peene ka waqt ho gaya!',
    'push_water_channel': 'Water Reminders',
    'push_water_channel_desc': 'Pani peene ke reminders',
    'push_instant_channel': 'Foori Notifications',
    'push_instant_channel_desc': 'Foori notifications',
    'push_goal_title': '🎉 Goal Hasil Ho Gaya!',
    'push_goal_body': 'Mubarak ho! Aapne apna {goal} goal mukammal kar liya!',
    'push_done_title': '💪 Workout Mukammal!',
    'push_done_body': 'Shabash! Aaj aapne zabardast workout kiya!',
    'push_quote_1': 'Sirf wo workout bura hai jo hua hi nahi! 💪',
    'push_quote_2':
        'Aapka jism ye kar sakta hai. Bas apne dimagh ko manana hai! 🧠',
    'push_quote_3': 'Aaj dard, kal taqat! 🔥',
    'push_quote_4': 'Thakne par mat ruko. Kaam mukammal hone par ruko! 🏆',
    'push_quote_5':
        'Fitness doosron se behtar hone ka naam nahi. Ye pehle se behtar hone ka naam hai! ⭐',
    'push_quote_6':
        'Aaj jo dard mehsoos ho raha hai wahi kal ki taqat banega! 💥',
    'push_quote_7':
        'Khud ko aage badhao kyunke aapke liye koi aur ye nahi karega! 🚀',
    'push_quote_8': 'Kamyabi self-discipline se shuru hoti hai! 🎯',
    'push_quote_9': 'Khud ko apne aap pe fakhar karne do! 👏',
    'push_quote_10': 'Apne aap pe aur apni salahiyaton pe yaqeen rakho! ✨',
    'food_search_serving_label': 'Serving: {qty}',
    'scanner_camera_gallery_hint':
        'Camera se click karo ya gallery se pick karo',
    'lang_select_continue_en': 'Continue',
    'lang_select_continue_ur': 'Aagay Barho',
    'shell_nav_home': 'Home',
    'shell_nav_nutrition': 'Nutrition',
    'shell_nav_workout': 'Workout',
    'shell_nav_progress': 'Progress',
    'shell_nav_profile': 'Profile',
    'shell_champ_fallback': 'Champ',
    'shell_ai_coach_title': 'FitGenie AI Coach',
    'shell_about_ai_coach': 'AI Coach Ke Baare Mein',

    // ==========================================
    // GENDER / LEVEL / GOAL (display labels)
    // ==========================================
    'gender_male': 'Mard',
    'gender_female': 'Aurat',
    'gender_other': 'Other',
    'level_beginner': 'Beginner',
    'level_intermediate': 'Intermediate',
    'level_advanced': 'Advanced',
    'goal_lose_weight': 'Wazn Kam Karo',
    'goal_build_muscle': 'Muscle Banayo',
    'goal_maintain': 'Maintain Rakho',
    'goal_get_fit': 'Fit Bano',
    'onboarding_change_later': 'Ye baad mein Settings se change kar sakte ho',
    'unit_cm': 'cm',
    'unit_ft_in': 'ft/in',

    // ==========================================
    // OFFLINE / SET TIMER / STEPS WIDGETS
    // ==========================================
    'offline_banner': 'Aap offline hain',
    'offline_mode': 'Offline Mode',
    'offline_sync_hint': 'online hone par data sync ho jayega',
    'set_weight': 'Weight',
    'set_reps': 'Reps',
    'set_failure': 'Failure tak gaye?',
    'set_finish': 'Set Khatam ✅',
    'set_start': 'Set Shuru Karo',
    'set_log': 'Set Log Karo',
    'set_save_error': 'Set save nahi hua, dobara try karo',
    'timer_in_progress': 'SET CHAL RAHA HAI',
    'timer_ready': 'TAIYAR',
    'timer_rest': 'AARAM',
    'timer_skip_rest': 'Rest Skip Karo',
    'timer_go_next': 'CHALO! AGLA SET',
    'steps_title': 'Step Counter',
    'steps_enable_permission': 'Permission Do',
    'steps_of_goal': '{goal} mein se',
    'steps_goal_achieved': '🎉 Goal Complete! Zabardast!',
    'steps_percent_goal': 'Daily goal ka {percent}%',
    'steps_permission_needed': 'Permission chahiye',
    'steps_initializing': 'Shuru ho raha hai...',
    'steps_walking': 'Chal rahe ho',
    'steps_idle': 'Idle',
    'steps_tracking': 'Track ho raha hai',
    'label_kcal': 'kcal',
    'label_km': 'km',
    'label_min': 'min',
    'label_exercises': 'Exercises',
    'label_water': 'Pani',
    'label_glasses': 'glasses',
    'common_ok': 'Theek hai',

    // ==========================================
    // CALORIES EXTRA
    // ==========================================
    'calories_today': 'Aaj',
    'calories_yesterday': 'Kal',
    'meal_breakfast': '🍳 Nashta',
    'meal_lunch': '🍲 Lunch',
    'meal_dinner': '🍛 Dinner',
    'meal_snacks': '🍪 Snacks',
    'calories_save_template': 'Meal Template Save Karo 💾',
    'calories_save_meal': 'Meal Save Karo',
    'calories_goals_title': 'Nutrition Goals 🎯',
    'calories_goal_calories': 'Calories Goal',
    'calories_goal_protein': 'Protein Goal',
    'calories_goal_carbs': 'Carbs Goal',
    'calories_goal_fats': 'Fats Goal',
    'calories_goal_water': 'Pani Goal',
    'calories_custom_entry': 'Custom Food Entry ✍️',
    'calories_edit_food': 'Food Edit Karo ✏️',
    'calories_custom_hint':
        'Ye fallback option hai. Better experience ke liye Search Food use karo.',
    'calories_food_name': 'Food Ka Naam',
    'calories_quantity': 'Quantity / Serving',
    'calories_add_food': 'Food Add Karo',
    'calories_update_food': 'Food Update Karo',
    'calories_template_name_hint': 'e.g. Mera Nashta',
    'lang_desc_english': 'Sab kuch English mein',
    'lang_desc_urdu': 'Roman Urdu mein',

    // ==========================================
    // MUSCLE GROUPS (display)
    // ==========================================
    'muscle_chest': 'Chest',
    'muscle_back': 'Back',
    'muscle_legs': 'Legs',
    'muscle_arms': 'Arms',
    'muscle_shoulders': 'Shoulders',
    'muscle_biceps': 'Biceps',
    'muscle_triceps': 'Triceps',
    'muscle_core': 'Core',
    'muscle_cardio': 'Cardio',

    'shell_clear_chat': 'Chat Clear Karein',
    // l10n-r1a
    'field_full_name': 'Poora Naam',
    'progress_weekdays_short': 'PIR,MNG,BDH,JMT,JMA,HFT,ITW',
    'progress_weight_since': '{date} se {arrow} {kg} kg',
    'signup_confirm_required': 'Apna password confirm karein.',
    'signup_passwords_mismatch': 'Passwords match nahi karte.',
    'signup_accept_terms': 'Meherbani karke Terms & Conditions accept karein.',
    'signup_password_hint': 'Password (8+ characters, A-Z, 0-9, @#)',
    'signup_confirm_password_hint': 'Password Confirm Karein',
    'signup_terms_of_service': 'Terms of Service',
    'signup_and': ' aur ',
    'signup_privacy_policy': 'Privacy Policy',
    'signup_terms_suffix': ' se agree karta hoon.',
    // l10n-r1b
    'profile_details': 'Tafseel',
    'profile_gfit_health_connect': 'Health Connect available hai',
    'profile_gfit_activity_permission': 'Activity ki ijazat',
    'profile_gfit_authorized': 'Google Fit authorize hai',
    'profile_gfit_data_syncing': 'Data sync ho raha hai',
    'profile_gfit_status_connected': 'Connect hai aur sync ho raha hai',
    'profile_gfit_status_connected_no_data':
        'Connect hai · data dekhne ke liye chalein',
    'profile_gfit_status_connecting': 'Connect ho raha hai...',
    'profile_gfit_status_not_authorized': 'Authorization zaroori hai',
    'profile_gfit_status_permission_denied': 'Ijazat nahi mili',
    'profile_gfit_status_unavailable': 'Health Connect install nahi hai',
    'profile_gfit_status_disconnected': 'Connect nahi hai',
    'profile_gfit_status_error': 'Kuch masla ho gaya',
    'profile_confirm_password': 'Password confirm karein',
    'profile_enter_password': 'Apna password likhein',
    'profile_confirm': 'Confirm karein',
    'profile_verification_failed':
        'Verification nakaam ho gayi. Dobara koshish karein.',
    // l10n-r1c
    'profile_height_cm': 'Qad (cm)',
    'profile_age': 'Umar',
    'profile_calories_kcal': 'Calories (kcal)',
    'profile_protein_g': 'Protein (g)',
    'goal_stay_fit': 'Fit Raho',
    'goal_gain_strength': 'Taqat Badhao',
    // l10n-r2a
    'calories_kcal_left': '{n} kcal baqi',
    'calories_kcal_over': '{n} kcal zyada',
    'calories_food_fallback': 'Khana',
    // l10n-r2b
    'dashboard_meal_pick_title': 'Kis meal mein add karein? 🍽️',
    'dashboard_coach_hint': 'Apne coach se kuch bhi poochein',
    // l10n-r3b
    'library_body_mixed': 'Mix',
    'library_more_exercises': '+{count} aur exercises',
    'library_selected_count': '{count} chuni gayi exercises',
    // l10n-r3c
    'onboarding_save_error': 'Kuch masla ho gaya: {error}',
    // l10n-r3a
    'workout_detail_sets_completed': '{count} sets mukammal',
    // l10n-r4a
    'ai_chat_empty': 'Kuch toh likh bhai! 😄',
    'ai_not_configured': '❌ AI service set nahi hai. Baad mein try kar.',
    'ai_msg_too_long':
        'Bhai message thoda chhota rakh — 500 characters max! ✂️',
    'ai_no_response': 'Koi response nahi aaya, dobara try kar.',
    'ai_image_too_large': 'Photo bahut badi hai',
    'ai_image_too_large_tip':
        'Photo 10MB se chhoti honi chahiye. Compress karke bhejo.',
    'ai_analysis_failed_tip':
        'Analysis nahi ho payi. Manually enter karo ya clear photo lo.',
    // l10n-r4b
    'step_err_no_health_connect':
        'Is device par Health Connect app install nahi hai',
    'step_err_no_permission': 'Activity Recognition ki permission nahi mili',
    'step_err_not_authorized':
        'Google Fit authorize nahi hai. Connect dabao aur sign in karo.',
    'step_err_no_data':
        'Connect ho gaya par abhi step data nahi hai. Thode kadam chalo!',
    'step_err_check_failed': 'Status check karne mein error: {error}',
    // l10n-r5a
    'snackbar_title_success': 'Ho gaya!',
    'snackbar_title_error': 'Thora sa masla ho gaya',
    'snackbar_title_warning': 'Zara dhyan se',
    'snackbar_title_info': 'Note',
    'snackbar_friendly_error':
        'Kuch theek se nahi hua. Dobara try karo, sab safe hai.',
    // l10n-r5b
    'saved_meals_more_items': '+{count} aur items',
    'saved_meal_type_breakfast': 'Nashta',
    'saved_meal_type_lunch': 'Lunch',
    'saved_meal_type_dinner': 'Dinner',
    'saved_meal_type_snacks': 'Snacks',
    'food_cat_breakfast': 'Nashta',
    'food_cat_daily_meals': 'Roz ka Khana',
    'food_cat_dairy': 'Dairy',
    'food_cat_desi_dishes': 'Desi Khane',
    'food_cat_drinks': 'Drinks',
    'food_cat_fruits': 'Phal',
    'food_cat_legumes': 'Daalein',
    'food_cat_protein': 'Protein',
    'food_cat_snacks': 'Snacks',
    'food_cat_staples': 'Bunyadi Khana',
    'food_cat_vegetables': 'Sabziyan',
    // l10n-r5c
    'chat_msg_workout': 'Aaj ke liye best workout plan batao',
    'chat_msg_diet': 'Mera diet plan bana do',
    'chat_msg_motivate': 'Mujhe motivate karo!',
    'chat_msg_weight_loss': 'Weight loss tips do',
    'chat_msg_muscle_gain': 'Muscle kaise banaye?',
    'chat_msg_hydration': 'Pani kitna peena chahiye?',
    'challenges_badge_unlocked': '✅ Unlock ho gaya!',
    // l10n-r5d
    'off_unknown_product': 'Anjaan Product',
    'off_per_100g': '100g ke hisaab se',
    'off_serving_per_100g': '{size} (100g ke hisaab se values)',
    'off_nutri_good': 'Nutri-Score: {grade} — acha choice hai!',
    'off_nutri_bad': 'Nutri-Score: {grade} — kam khao, ya alternative dhoondo.',
    'off_nutri_na': 'Nutri-Score is product ke lia available nahi hai.',

    // ==========================================
    // PRO PAYWALL v2
    // ==========================================
    'pro_h1':
        'AI coach tumhari last 14 din ki training se aaj ka workout banata hai',
    'pro_h2': 'Poore din ka desi meal plan, macros ke sath',
    'pro_h3': 'Har exercise ke liye agla weight aur reps suggest',
    'pro_h4': 'Har Sunday tumhari progress report',
    'pro_h5': 'Muscle-wise volume aur strength trends',
    'pro_h6': 'Saare achievements aur weekly streak freeze',
    'pro_more_features':
        'Aur bhi: rozana 15 meal scans, unlimited AI coach, koi ads nahi.',
    'pro_unavailable_offerings':
        'Pro abhi available nahi hai. Thori der baad dobara try karein.',
    'pro_network_error':
        'Google Play se rabta nahi ho saka. Internet check karke retry karein.',
    'pro_retry': 'Retry',
    'pro_save_badge': '{percent}% bachat',
    'pro_trial_badge': '{count} din free trial',
    'pro_trial_badge_short': 'Free trial',
    'pro_trial_then_price': '{count} din free trial, phir {price} {period}',
    'pro_trial_then_price_short': 'Free trial, phir {price} {period}',
    'pro_renew_note':
        'Cancel na karein to khud renew hoga · Google Play se kabhi bhi cancel karein',
    'pro_restore_offline':
        'Google Play se rabta nahi ho saka. Internet check karke dobara try karein.',
    'pro_connect_failed':
        'Google Play abhi connect nahi hua. Internet check karke Retry dabayein.',
    'pro_err_declined':
        'Payment decline ho gayi. Koi doosra payment method try karein.',
    'pro_err_already_owned':
        'Is Google account par Pro pehle se hai. Restore purchases dabayein.',
    'pro_err_billing':
        'Is device par Google Play billing available nahi hai. Play Store update karke try karein.',
    'pro_err_generic': 'Purchase mukammal nahi hui. Dobara try karein.',
    'pro_billing_issue':
        'Payment fail hui. Pro active rakhne ke liye Google Play mein card update karein.',
    'profile_manage_subscription': 'Subscription manage karein',
    'pro_terms_link': 'Terms of Service',
    'pro_privacy_link': 'Privacy Policy',
    'pro_and': ' aur ',
    'pro_manage': 'Subscription manage karein',
    'pro_plan_name': 'Mojooda plan',
    'pro_renews_on': '{date} ko renew hoga',
    'pro_expires_on': '{date} ko khatam hoga',
    'pro_plan_monthly_price': 'Mahina · {price}',
    'pro_plan_yearly_price': 'Saalana · {price}',
    'pro_plan_price': '{price} / period',
    'pro_price_missing': 'Price available nahi',
    'profile_pro_renew': '{date} ko renew',
    'profile_pro_expires': '{date} ko khatam',
    'profile_pro_free_prices': 'Mahina {monthly} · Saal {yearly}',

    // ==========================================
    // QUOTA CHIPS
    // ==========================================
    'chat_go_pro': 'Pro lein',
    'quota_left_scans': 'Aaj {left}/{limit} scans baqi',
    'quota_left_chat': 'Aaj {left}/{limit} messages baqi',
    'quota_unlimited_chat': 'Unlimited messages',

    // ==========================================
    // ACHIEVEMENTS / BADGES
    // ==========================================
    'badges_title': 'Achievements',
    'badges_sub': 'Training, logging aur consistency se badges unlock karein.',
    'badges_progress': '{current}/{target}',
    'badges_unlocked': 'Unlocked',
    'badges_pro_only': 'Pro',
    'badges_unlock_title': 'Badge unlock ho gaya!',
    'badges_unlock_push_title': 'Badge unlock 🎉',
    'badges_unlock_push_body': '{badge} — shabash, aise hi chalta rahe!',
    'badges_empty':
        'Pehla badge unlock karne ke liye workout ya meal log karein.',
    'badges_streak_freeze': 'Weekly streak freeze',
    'badges_streak_freeze_sub': 'Is hafte ek chhuta din bachayein.',
    'badges_streak_freeze_used': 'Is hafte use ho gaya',
    'badges_streak_freeze_ready': 'Ab available',
    'badges_streak_freeze_saved':
        'Is hafte ke liye streak freeze save ho gaya.',
    'badges_streak_freeze_pro': 'Streak freeze Pro feature hai.',
    'workout_new_pr': 'Naya PR!',
    'workout_heavy_lift': 'Heavy lift — tumhare best ka 85%',
    'workout_est_1rm': 'Est. 1RM {value} kg',
    'badge_first_workout_title': 'Pehla Rep',
    'badge_first_workout_desc': 'Apna pehla workout mukammal karein.',
    'badge_workout_10_title': 'Regular',
    'badge_workout_10_desc': '10 workouts mukammal karein.',
    'badge_workout_50_title': 'Gym Rat',
    'badge_workout_50_desc': '50 workouts mukammal karein.',
    'badge_streak_3_title': 'Teen Din',
    'badge_streak_3_desc': '3 din lagatar train karein.',
    'badge_streak_7_title': 'Hafta Warrior',
    'badge_streak_7_desc': '7 din lagatar train karein.',
    'badge_streak_30_title': 'Iron Month',
    'badge_streak_30_desc': '30 din lagatar train karein.',
    'badge_first_scan_title': 'Pehla Scan',
    'badge_first_scan_desc': 'Apna pehla meal scan karein.',
    'badge_scan_25_title': 'Food Detective',
    'badge_scan_25_desc': '25 meals scan karein.',
    'badge_scan_100_title': 'Macro Master',
    'badge_scan_100_desc': '100 meals scan karein.',
    'badge_water_7_title': 'Hydrated',
    'badge_water_7_desc': '7 din water goal hit karein.',
    'badge_protein_7_title': 'Protein Pro',
    'badge_protein_7_desc': '7 din protein goal hit karein.',
    'badge_protein_100_title': 'Protein Machine',
    'badge_protein_100_desc': '100 din protein goal hit karein.',
    'badge_steps_7_title': 'On the Move',
    'badge_steps_7_desc': '7 din step goal hit karein.',
    'badge_pr_first_title': 'Personal Best',
    'badge_pr_first_desc': 'Apna pehla weight PR set karein.',
    'badge_pr_10_title': 'PR Hunter',
    'badge_pr_10_desc': '10 PRs set karein.',
    'badge_heavy_first_title': 'Heavy Lifter',
    'badge_heavy_first_desc': 'Apne best est-1RM ka 85% uthayein.',
    'badge_perfect_week_title': 'Perfect Week',
    'badge_perfect_week_desc': '7 din lagatar saare daily goals hit karein.',
    'badge_volume_100k_title': '100 Tonnes',
    'badge_volume_100k_desc': '100,000 kg total volume uthayein.',
    'badge_consistency_12w_title': 'Three Months Strong',
    'badge_consistency_12w_desc': '12 hafte tak har hafte 3+ din train karein.',

    // ==========================================
    // SMART WORKOUT COACH
    // ==========================================
    'coach_title': 'Aaj ka Coach',
    'coach_sub': 'Tumhari last 14 din ki training se bana.',
    'coach_build': 'Aaj ka workout banayein',
    'coach_rebuild': 'Naya banao',
    'coach_free_used': 'AI coach workouts Pro mein milte hain.',
    'coach_limit_title': 'Coach limit poori ho gayi',
    'coach_limit_body':
        'Pro mein rozana 3 AI coach workouts milte hain aur regenerate bhi.',
    'ai_quota_body':
        'AI ki limit poori ho gayi hai. {time} par reset hogi. Extra kuch nahi katega.',
    'coach_pro_title': 'Smart Workout Coach Pro hai',
    'coach_pro_body':
        'Rozana 3 coach workouts, last 14 din ki training se bane hue.',
    'coach_error':
        'Abhi workout nahi ban saka. Limit se kuch nahi kata — dobara try karein.',
    'coach_no_history':
        'Pehle kuch workouts log karein taake coach tumhari level samjhe.',
    'coach_sets_reps': '{sets} × {reps}',
    'coach_next_set': 'Agla: {weight} kg × {reps}',
    'coach_hold': 'Pichla weight repeat karein',
    'coach_deload_title': 'Deload alert',
    'coach_deload_body':
        '{exercise} {sessions} sessions se gir raha hai. Is hafte ~10% weight kam karein.',
    'coach_last_session': 'Pichla: {weight} kg × {reps}',
    'coach_no_ai':
        'AI offline hai — plan suggestions ke baghair dikha rahe hain.',
    'coach_start': 'Yeh workout shuru karein',
    'coach_rest_day': 'Rest day — recovery bhi plan ka hissa hai.',
    'coach_free_week_note': 'Pro: AI coach workouts',
    'coach_progress_title': 'Progressive overload',
    'coach_recent': 'Recent training',
    'coach_trained': 'Train kiya: {muscles}',

    // ==========================================
    // FULL-DAY MEAL PLAN
    // ==========================================
    'meal_plan_title': 'Poore din ka meal plan',
    'meal_plan_sub': 'Desi khane, tumhari calories aur macros ke hisab se.',
    'meal_plan_build': 'Aaj ka plan banayein',
    'meal_plan_rebuild': 'Naya plan',
    'meal_plan_swap': 'Swap',
    'meal_plan_swap_done': 'Meal swap ho gaya.',
    'meal_plan_limit_title': 'Meal plan limit poori',
    'meal_plan_limit_body':
        'Pro mein rozana 2 naye meal plans aur meal swaps milte hain.',
    'meal_plan_pro_title': 'Full-day meal plan Pro hai',
    'meal_plan_pro_body':
        'Rozana 2 generations, asli desi khane, aur meal swaps.',
    'meal_plan_free_sample': 'Free sample plan',
    'meal_plan_error':
        'Abhi plan nahi ban saka. Dobara try karein — limit se kuch nahi kata.',
    'meal_plan_empty': 'Aaj ke liye koi plan nahi.',
    'meal_plan_total': '{calories} kcal · {protein}g protein',
    'meal_plan_add': 'Aaj mein add karein',
    'meal_plan_added': 'Plan aaj ke meals mein add ho gaya.',
    'meal_plan_added_partial': 'Jo aaj ke log mein fit hua wo add kar diya.',
    'meal_plan_breakfast': 'Nashta',
    'meal_plan_lunch': 'Lunch',
    'meal_plan_dinner': 'Dinner',
    'meal_plan_snacks': 'Snacks',
    'meal_plan_calories_short': 'kcal',
    'meal_plan_no_meals': 'Is slot mein koi meal nahi.',
    'meal_gap_title': 'Gap poora karein',
    'meal_gap_protein': 'Protein {grams} g kam hai — {food} add karein.',
    'meal_gap_calories': '{grams} kcal kam hain — {food} fit ho jayega.',
    'meal_gap_carbs': 'Carbs {grams} g kam hain — {food} try karein.',
    'meal_gap_fats': 'Fats {grams} g kam hain — {food} add karein.',
    'meal_gap_done': 'Saare macros track par hain. Shabash.',
    'meal_gap_pro_only': 'Nutrient-gap hints Pro feature hain.',
    'meal_notif_title': 'Meal reminders',
    'meal_notif_sub_free':
        'Fixed times: nashta 9:00, lunch 13:30, dinner 20:00.',
    'meal_notif_sub_pro': 'Apne times aur quiet hours set karein.',
    'meal_notif_on': 'Meal reminders on',
    'meal_notif_off': 'Meal reminders off',
    'meal_notif_body_breakfast': 'Nashte ka time — aaj ka plan dekhein.',
    'meal_notif_body_lunch': 'Lunch ka time — aaj ka plan dekhein.',
    'meal_notif_body_dinner': 'Dinner ka time — aaj ka plan dekhein.',
    'meal_push_channel': 'Meal reminders',
    'meal_push_channel_desc': 'Nashta, lunch aur dinner reminders',
    'meal_notif_custom_pro': 'Custom times aur quiet hours Pro hain.',
    'meal_notif_quiet_start': 'Quiet from',
    'meal_notif_quiet_end': 'Quiet until',
    'meal_notif_saved': 'Meal reminder times save ho gaye.',

    // ==========================================
    // WEEKLY REPORT + ADVANCED STATS
    // ==========================================
    'report_title': 'Weekly report',
    'report_sub': 'Tumhara hafta ek nazar mein.',
    'report_week': '{date} ka hafta',
    'report_workouts': 'Workouts',
    'report_volume': 'Volume',
    'report_nutrition': 'Nutrition adherence',
    'report_suggestion': 'Agle hafte',
    'report_generate': 'Is hafte ki report banayein',
    'report_pro_title': 'Weekly AI report Pro hai',
    'report_pro_body':
        'Har Sunday report: volume, adherence aur agle hafte ka ek focus.',
    'report_empty': 'Is hafte abhi koi training log nahi hui.',
    'report_nutrition_day': '{calories} kcal · {protein}g protein',
    'report_adherence': '{percent}% din target par',
    'report_kg': 'kg',
    'report_sunday_note': 'Report har Sunday shaam ko aati hai.',
    'stats_title': 'Advanced stats',
    'stats_sub': 'Volume, strength aur body weight.',
    'stats_muscle_volume': 'Hafta-wise muscle group volume',
    'stats_strength': 'Har lift ka strength trend',
    'stats_bodyweight': 'Body-weight trend',
    'stats_no_data': 'Abhi itna data nahi hai.',
    'stats_pro_teaser':
        'Muscle-wise volume aur strength trends Pro feature hain.',
    'stats_this_week': 'Is hafte',
    'stats_last_week': 'Pichla hafta',
    'stats_kg': 'kg',
    'stats_sets': 'sets',
    'stats_best': 'Best {value} kg',
    'push_report_title': 'Tumhari weekly report tayyar hai',
    'push_report_body': 'Workouts, volume aur agle hafte ka focus dekhein.',
    'push_report_channel': 'Weekly report',
    'push_report_channel_desc': 'Har Sunday shaam',
  };

  // ──────────────────────────────────────────
  // 📖 Get String by Key
  // ──────────────────────────────────────────

  static String get(String key, {Map<String, String>? params}) {
    final isEnglish = LanguageProvider().isEnglish;
    final map = isEnglish ? _en : _ur;

    String? value = map[key];

    if (value == null) {
      debugPrint('⚠️ Missing string key: $key');
      return key;
    }

    // Replace parameters
    if (params != null) {
      params.forEach((k, v) {
        value = value!.replaceAll('{$k}', v);
      });
    }

    return value!;
  }

  // ──────────────────────────────────────────
  // 📖 Convenience Getters
  // ──────────────────────────────────────────

  static String get onboardingWelcome => get('onboarding_welcome');
  static String get onboardingSubtitle => get('onboarding_subtitle');
  static String get onboardingGender => get('onboarding_gender');
  static String get onboardingGenderSub => get('onboarding_gender_sub');
  static String get onboardingAge => get('onboarding_age');
  static String get onboardingAgeSub => get('onboarding_age_sub');
  static String get onboardingHeight => get('onboarding_height');
  static String get onboardingHeightSub => get('onboarding_height_sub');
  static String get onboardingLevel => get('onboarding_level');
  static String get onboardingLevelSub => get('onboarding_level_sub');
  static String get onboardingGoal => get('onboarding_goal');
  static String get onboardingGoalSub => get('onboarding_goal_sub');
  static String get onboardingNext => get('onboarding_next');
  static String get onboardingStart => get('onboarding_start');
  static String get onboardingBack => get('onboarding_back');
}
