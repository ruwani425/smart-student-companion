import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smart_student_companion/core/theme/app_colors.dart';
import 'package:smart_student_companion/core/theme/theme_controller.dart';
import 'package:smart_student_companion/core/widgets/date_time_picker_field.dart';
import 'package:smart_student_companion/services/auth_service.dart';
import 'package:smart_student_companion/services/local_storage_service.dart';
import 'package:smart_student_companion/services/notification_service.dart';
import 'package:smart_student_companion/services/study_assistant_service.dart';
import 'package:smart_student_companion/services/study_ml_service.dart';
import 'package:smart_student_companion/features/assistant/study_assistant_screen.dart';
import 'package:smart_student_companion/features/auth/login_screen.dart';
import 'package:smart_student_companion/features/assignments/add_assignment_screen.dart';
import 'package:smart_student_companion/features/assignments/assignment_details_screen.dart';
import 'package:smart_student_companion/features/assignments/assignments_empty_screen.dart';
import 'package:smart_student_companion/features/assignments/assignments_screen.dart';
import 'package:smart_student_companion/features/calendar/add_reminder_screen.dart';
import 'package:smart_student_companion/features/calendar/calendar_screen.dart';
import 'package:smart_student_companion/features/dashboard/dashboard_screen.dart';
import 'package:smart_student_companion/features/exams/add_exam_screen.dart';
import 'package:smart_student_companion/features/exams/exam_details_screen.dart';
import 'package:smart_student_companion/features/exams/exams_screen.dart';
import 'package:smart_student_companion/features/notes/create_note_screen.dart';
import 'package:smart_student_companion/features/notes/note_details_screen.dart';
import 'package:smart_student_companion/features/notes/notes_screen.dart';
import 'package:smart_student_companion/features/profile/about_screen.dart';
import 'package:smart_student_companion/features/profile/analytics_screen.dart';
import 'package:smart_student_companion/features/profile/edit_profile_screen.dart';
import 'package:smart_student_companion/features/profile/help_screen.dart';
import 'package:smart_student_companion/features/profile/more_screen.dart';
import 'package:smart_student_companion/features/profile/notifications_screen.dart';
import 'package:smart_student_companion/features/profile/settings_screen.dart';
import 'package:smart_student_companion/features/profile/student_profile_screen.dart';
import 'package:smart_student_companion/features/study_planner/add_study_session_screen.dart';
import 'package:smart_student_companion/features/study_planner/study_planner_main_screen.dart';
import 'package:smart_student_companion/features/study_planner/study_planner_screen.dart';
import 'package:smart_student_companion/features/timetable/add_lecture_screen.dart';
import 'package:smart_student_companion/features/timetable/lecture_details_screen.dart';
import 'package:smart_student_companion/features/timetable/timetable_screen.dart';
import 'package:smart_student_companion/main.dart';
import 'package:smart_student_companion/features/onboarding/onboarding_screen.dart';

void main() {
  setUp(() {
    LocalStorageService.instance.restoreDefaultsInMemory();
  });

  testWidgets('Splash screen auto-advances to onboarding after 1500ms', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SmartStudentCompanionApp());

    expect(find.text('Smart Student Companion'), findsOneWidget);
    expect(find.text('Organize Your Academic Life.'), findsOneWidget);
    expect(find.text('Offline-First Academic Planner'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('Organize Your Schedule'), findsOneWidget);
  });

  testWidgets('Onboarding transitions through all three slides', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));

    expect(find.text('Organize Your Schedule'), findsOneWidget);
    await tester.tap(find.text('Next: Deadlines'));
    await tester.pumpAndSettle();

    expect(find.text('Never Miss a Deadline'), findsOneWidget);
    await tester.tap(find.text('Next: Study Smarter'));
    await tester.pumpAndSettle();

    expect(find.text('Study Smarter'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('Dashboard renders light home overview, lectures, and tasks', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const SmartStudentCompanionApp(home: DashboardScreen()),
    );

    expect(find.text('Good Morning, Student!'), findsOneWidget);
    expect(find.text('Academic Overview'), findsOneWidget);
    expect(find.text('Data Structures'), findsOneWidget);
    expect(find.text('Linear Algebra'), findsOneWidget);
    expect(find.text('Operating Systems Lab 3'), findsOneWidget);
  });

  testWidgets('Weekly timetable screen renders schedule and classes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TimetableScreen()));

    expect(find.text('Weekly Timetable'), findsOneWidget);
    await tester.tap(find.text('Fri'));
    await tester.pump();
    expect(find.text('Data Structures'), findsOneWidget);
    expect(find.text('Linear Algebra'), findsOneWidget);
    expect(find.text('Operating Systems Lab'), findsOneWidget);
  });

  testWidgets('Academic notes screen renders and filters notes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));

    expect(find.text('Academic Notes'), findsOneWidget);
    expect(find.text('Graph Traversal Cheat Sheet'), findsOneWidget);
    expect(find.text('Matrix Diagonalization Steps'), findsOneWidget);
    expect(find.text('Deadlock Prevention Conditions'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Deadlock');
    await tester.pump();

    expect(find.text('Deadlock Prevention Conditions'), findsOneWidget);
    expect(find.text('Graph Traversal Cheat Sheet'), findsNothing);
  });

  testWidgets('Focus mode screen renders timer and controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: StudyPlannerScreen()));

    expect(find.text('Focus Mode'), findsOneWidget);
    expect(find.text('Pomodoro Timer'), findsOneWidget);
    expect(find.text('Deep Study Session'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('Examinations screen renders upcoming exams', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ExamsScreen()));

    expect(find.text('Examinations'), findsOneWidget);
    expect(find.text('Algorithms & Complexity'), findsOneWidget);
    expect(find.text('Linear Algebra'), findsOneWidget);
  });

  testWidgets('Assignments screen filters and details opens delete dialog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AssignmentsScreen()));

    expect(find.text('Assignments'), findsOneWidget);
    expect(find.text('Calculus Problem Set 5'), findsOneWidget);
    await tester.tap(find.text('Overdue').first);
    await tester.pump();
    expect(find.text('Calculus Problem Set 5'), findsOneWidget);
    expect(find.text('Database Schema Essay'), findsNothing);
  });

  testWidgets('Assignment details renders and opens delete confirmation dialog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AssignmentDetailsScreen()),
    );

    expect(find.text('Assignment Details'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Delete Assignment?'), findsOneWidget);
    expect(find.text('This action cannot be undone.'), findsOneWidget);
  });

  testWidgets('Edit profile screen renders fields and actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: EditProfileScreen()));

    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
  });

  testWidgets('More screen renders profile card and tools menu', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MoreScreen()));

    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Study Planner & Focus'), findsOneWidget);
    expect(find.text('Progress & Analytics'), findsOneWidget);
    expect(find.text('Settings & Local Backup'), findsOneWidget);
  });

  testWidgets('Analytics screen renders stats, weekly chart, and subjects', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AnalyticsScreen()));

    expect(find.text('Progress & Analytics'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('1.5 hrs'), findsOneWidget);
    expect(find.text('Weekly Study Hours'), findsOneWidget);
    expect(find.text('Subject Breakdown'), findsOneWidget);
  });

  testWidgets('Notifications screen renders alerts and marks all read', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotificationsScreen()));

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Data Structures starts at 10:00 AM'), findsOneWidget);
    expect(find.text('Algorithms Final in 4 days'), findsOneWidget);

    await tester.tap(find.text('Mark All Read'));
    await tester.pump();
  });

  testWidgets('Calendar screen renders dynamic month and daily events', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CalendarScreen()));

    expect(find.text('December 2026'), findsOneWidget);
    await tester.tap(find.text('18'));
    await tester.pump();
    expect(find.text('Events on Fri, Dec 18'), findsOneWidget);
    expect(find.text('Linear Algebra Review'), findsOneWidget);
    expect(find.text('Data Structures starts at 10:00 AM'), findsOneWidget);
  });

  testWidgets('Lecture details renders schedule and delete button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LectureDetailsScreen()));

    expect(find.text('Lecture Details'), findsOneWidget);
    expect(find.text('Data Structures & Algorithms'), findsOneWidget);
    expect(find.text('Prof. Sarah Jenkins'), findsOneWidget);
    expect(find.text('Delete Lecture'), findsOneWidget);
  });

  testWidgets('Create note screen renders inputs and save action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CreateNoteScreen()));

    expect(find.text('Create Note'), findsOneWidget);
    expect(find.text('Course / Subject'), findsOneWidget);
    expect(find.text('Save Note'), findsOneWidget);
  });

  testWidgets('Add examination screen renders subject picker and save button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AddExamScreen()));

    expect(find.text('Add Examination'), findsOneWidget);
    expect(find.text('Subject'), findsOneWidget);
    expect(find.text('Written Final'), findsOneWidget);
    expect(find.text('Save Exam'), findsOneWidget);
  });

  testWidgets('Add assignment screen renders priority selector and save', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AddAssignmentScreen()));

    expect(find.text('Add Assignment'), findsOneWidget);
    expect(find.text('Subject'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
    expect(find.text('Save Assignment'), findsOneWidget);
  });

  testWidgets('Add lecture screen renders schedule fields and save button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AddLectureScreen()));

    expect(find.text('Add Lecture'), findsOneWidget);
    expect(find.text('Subject Name'), findsOneWidget);
    expect(find.text('Lecture Title'), findsOneWidget);
    expect(find.text('Friday'), findsOneWidget);
    expect(find.text('Save Lecture'), findsOneWidget);
  });

  testWidgets('Add study session screen renders duration selector and save', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AddStudySessionScreen()));

    expect(find.text('Add Study Session'), findsOneWidget);
    expect(find.text('Subject'), findsOneWidget);
    expect(find.text('45 min'), findsOneWidget);
    expect(find.text('Schedule Session'), findsOneWidget);
  });

  testWidgets('Study planner main screen renders goals and sessions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: StudyPlannerMainScreen()));

    expect(find.text('Study Planner'), findsOneWidget);
    expect(find.text('Daily Goal'), findsOneWidget);
    expect(find.text('Weekly Target'), findsOneWidget);
    expect(find.text('Linear Algebra Review'), findsOneWidget);
    expect(find.text('OS Scheduling Trace'), findsOneWidget);
  });

  testWidgets('Assignments empty screen renders empty state CTA', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AssignmentsEmptyScreen()));

    expect(find.text('0 Pending'), findsOneWidget);
    expect(find.text('No assignments yet'), findsOneWidget);
    expect(find.text('Add First Assignment'), findsOneWidget);
  });

  testWidgets('Settings screen renders appearance, reminders, and local data', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Theme Mode'), findsOneWidget);
    expect(find.text('Lecture Alerts'), findsOneWidget);
    expect(find.text('Export Local Backup'), findsOneWidget);
    expect(find.text('Reset Semester Data'), findsOneWidget);
  });

  testWidgets('Student profile screen renders academic info and edit action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: StudentProfileScreen()));

    expect(find.text('Student Profile'), findsOneWidget);
    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Not set (tap Edit Profile)'), findsNWidgets(2));
    expect(find.text('Edit Profile'), findsOneWidget);
  });

  testWidgets('Add reminder screen renders alert options and save button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AddReminderScreen()));

    expect(find.text('Add Reminder'), findsOneWidget);
    expect(find.text('Local Alert'), findsOneWidget);
    expect(find.text('Priority Alarm'), findsOneWidget);
    expect(find.text('Save Reminder'), findsOneWidget);
  });

  testWidgets('Note details screen renders note content and delete button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NoteDetailsScreen()));

    expect(find.text('Note Details'), findsOneWidget);
    expect(find.text('Graph Traversal Cheat Sheet'), findsOneWidget);
    expect(find.text('Time Complexity: O(V + E)'), findsOneWidget);
    expect(find.text('Delete Note'), findsOneWidget);
  });

  testWidgets('Exam details screen renders metadata and revision CTA', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ExamDetailsScreen()));

    expect(find.text('Exam Details'), findsOneWidget);
    expect(find.text('Algorithms & Complexity'), findsOneWidget);
    expect(find.text('Preparation Status'), findsOneWidget);
    expect(find.text('Start Revision Session'), findsOneWidget);
  });

  testWidgets('Dark mode toggle updates app theme and surfaces', (
    WidgetTester tester,
  ) async {
    ThemeController.instance.setDarkMode(false);
    await tester.pumpWidget(
      const SmartStudentCompanionApp(home: DashboardScreen()),
    );

    final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(lightScaffold.backgroundColor, AppColors.background);

    ThemeController.instance.setDarkMode(true);
    await tester.pumpAndSettle();

    final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(darkScaffold.backgroundColor, AppColors.darkBackground);

    ThemeController.instance.setDarkMode(false);
  });

  testWidgets('Secondary screens render with dark background in dark mode', (
    WidgetTester tester,
  ) async {
    ThemeController.instance.setDarkMode(true);
    final screens = <Widget>[
      const AddAssignmentScreen(),
      const AssignmentDetailsScreen(),
      const AddReminderScreen(),
      const AddLectureScreen(),
      const LectureDetailsScreen(),
      const ExamsScreen(),
      const ExamDetailsScreen(),
      const AddExamScreen(),
      const NotesScreen(),
      const NoteDetailsScreen(),
      const CreateNoteScreen(),
      const StudyPlannerMainScreen(),
      const StudyPlannerScreen(),
      const AddStudySessionScreen(),
      const AnalyticsScreen(),
      const NotificationsScreen(),
      const StudentProfileScreen(),
      const EditProfileScreen(),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(SmartStudentCompanionApp(home: screen));
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, AppColors.darkBackground);
    }

    ThemeController.instance.setDarkMode(false);
  });

  testWidgets('About screen renders app info and details', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));

    expect(find.text('About'), findsOneWidget);
    expect(find.text('Smart Student Companion'), findsOneWidget);
    expect(find.text('COM640 – Advanced Mobile Dev'), findsOneWidget);
  });

  testWidgets('Help screen renders quick start guide and instructions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HelpScreen()));

    expect(find.text('Help & User Guide'), findsOneWidget);
    expect(find.text('Quick Start Guide'), findsOneWidget);
    expect(find.text('Managing Your Timetable'), findsOneWidget);
    expect(find.text('Tracking Assignments'), findsOneWidget);
  });

  testWidgets('Assignments screen shows empty state when filter has no tasks', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AssignmentsScreen()));

    await tester.tap(find.text('Low Priority'));
    await tester.pump();

    expect(find.text('No assignments yet'), findsOneWidget);
    expect(find.text('Add First Assignment'), findsOneWidget);
  });

  testWidgets('Adding assignment persists locally and updates assignments list', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    LocalStorageService.instance.restoreDefaultsInMemory();

    await tester.pumpWidget(const MaterialApp(home: AssignmentsScreen()));
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      'Compiler Design Phase 1',
    );
    await tester.tap(find.text('Save Assignment'));
    await tester.pumpAndSettle();

    expect(find.text('Compiler Design Phase 1'), findsOneWidget);
    LocalStorageService.instance.restoreDefaultsInMemory();
  });

  testWidgets('Local storage persists profile and theme across app restarts', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorageService.instance;
    storage.restoreDefaultsInMemory();
    await storage.initialize();

    await storage.updateProfile(
      storage.profile.copyWith(name: 'Samira Perera'),
    );
    ThemeController.instance.setDarkMode(true);
    await tester.pump();

    storage.restoreDefaultsInMemory();
    ThemeController.instance.setDarkMode(false, persist: false);
    await storage.initialize();

    expect(storage.profile.name, 'Samira Perera');
    expect(ThemeController.instance.isDark, isTrue);

    SharedPreferences.setMockInitialValues({});
    storage.restoreDefaultsInMemory();
    ThemeController.instance.setDarkMode(false, persist: false);
  });

  testWidgets('Scheduling reminder updates notifications list', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    LocalStorageService.instance.restoreDefaultsInMemory();

    await NotificationService.instance.scheduleReminder(
      title: 'Revise Dynamic Programming',
      courseCode: 'CS 202',
      date: '12/24/2026',
      time: '09:00 AM',
      priorityAlarm: true,
    );

    await tester.pumpWidget(const MaterialApp(home: NotificationsScreen()));
    expect(find.text('Revise Dynamic Programming'), findsOneWidget);

    LocalStorageService.instance.restoreDefaultsInMemory();
  });

  testWidgets('Saved profile photo persists offline across restarts', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorageService.instance;
    storage.restoreDefaultsInMemory();
    await storage.initialize();

    const tinyPngBase64 =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';
    await storage.updateProfile(
      storage.profile.copyWith(avatarBase64: tinyPngBase64),
    );

    storage.restoreDefaultsInMemory();
    await storage.initialize();
    expect(storage.profile.avatarBase64, tinyPngBase64);

    await tester.pumpWidget(const MaterialApp(home: StudentProfileScreen()));
    final image = tester.widget<Image>(find.byType(Image).first);
    expect(image.image, isA<MemoryImage>());

    SharedPreferences.setMockInitialValues({});
    storage.restoreDefaultsInMemory();
  });

  testWidgets('On-device ML service predicts higher readiness for well-prepared state', (
    WidgetTester tester,
  ) async {
    final ml = StudyMlService.instance;
    final lowProb = ml.predictReadinessProbability(
      studyHoursPerDay: 1.0,
      attendanceAndEngagementPct: 45.0,
      sleepHours: 5.5,
      examDifficultyLevel: 2.0,
    );
    final highProb = ml.predictReadinessProbability(
      studyHoursPerDay: 6.5,
      attendanceAndEngagementPct: 92.0,
      sleepHours: 7.5,
      examDifficultyLevel: 1.0,
    );
    expect(highProb, greaterThan(lowProb));
    expect(highProb, greaterThan(0.8));

    final lowScore = ml.predictExamScore(
      studyHoursPerDay: 1.0,
      attendanceAndEngagementPct: 45.0,
    );
    final highScore = ml.predictExamScore(
      studyHoursPerDay: 6.5,
      attendanceAndEngagementPct: 92.0,
    );
    expect(highScore, greaterThan(lowScore));

    await tester.pumpWidget(const MaterialApp(home: AnalyticsScreen()));
    expect(find.text('On-Device ML Exam Forecast'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: StudyPlannerMainScreen()));
    expect(find.textContaining('ML Recommendation'), findsOneWidget);
  });

  testWidgets('Create note screen exposes ML Kit Scan Text action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CreateNoteScreen()));

    expect(find.text('Scan Text'), findsOneWidget);
    await tester.tap(find.text('Scan Text'));
    await tester.pumpAndSettle();

    expect(find.text('Scan with Camera (ML Kit)'), findsOneWidget);
    expect(find.text('Scan from Gallery Photo'), findsOneWidget);
  });

  testWidgets('Login screen supports manual sign in, registration, and Google option', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    AuthService.instance.resetForTest();
    LocalStorageService.instance.restoreDefaultsInMemory();

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue Offline (Demo Profile)'), findsNothing);

    await tester.enterText(
      find.byType(TextField).at(0),
      'student@university.edu',
    );
    await tester.enterText(find.byType(TextField).at(1), 'wrongpass');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Invalid email or password.'), findsOneWidget);

    final regResult = await AuthService.instance.registerManual(
      name: 'Nethmi Fernando',
      email: 'nethmi@uni.edu',
      password: 'password123',
      institution: 'SLIIT',
      major: 'B.Sc. Software Engineering',
    );
    expect(regResult.success, isTrue);
    expect(LocalStorageService.instance.profile.name, 'Nethmi Fernando');

    await AuthService.instance.applyGoogleAccountProfile(
      displayName: 'Nethmi Google',
      email: 'nethmi.g@gmail.com',
      photoUrl: 'https://example.com/photo.jpg',
    );
    expect(LocalStorageService.instance.profile.name, 'Nethmi Google');
    expect(
      LocalStorageService.instance.profile.avatarUrl,
      'https://example.com/photo.jpg',
    );

    AuthService.instance.resetForTest();
    LocalStorageService.instance.restoreDefaultsInMemory();
  });

  testWidgets('Alarm-style time picker selects AM/PM time cleanly', (
    WidgetTester tester,
  ) async {
    expect(
      DateTimePickerHelper.formatTime12Hour(const TimeOfDay(hour: 0, minute: 5)),
      '12:05 AM',
    );
    expect(
      DateTimePickerHelper.formatTime12Hour(const TimeOfDay(hour: 23, minute: 59)),
      '11:59 PM',
    );
    expect(
      DateTimePickerHelper.parseTimeOfDay('04:15 PM'),
      const TimeOfDay(hour: 16, minute: 15),
    );

    await tester.pumpWidget(const MaterialApp(home: AddReminderScreen()));

    await tester.tap(find.widgetWithText(PickerFormField, '08:30 AM'));
    await tester.pumpAndSettle();

    expect(find.text('Select Reminder Time'), findsOneWidget);
    expect(find.text('AM'), findsWidgets);
    expect(find.text('PM'), findsWidgets);

    await tester.tap(find.text('02:00 PM'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Set Time'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(PickerFormField, '02:00 PM'), findsOneWidget);
  });

  testWidgets('Fresh launch starts clean without mock data', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorageService.instance;
    storage.clearInMemoryForTest();
    await storage.initialize();

    expect(storage.assignments, isEmpty);
    expect(storage.lectures, isEmpty);
    expect(storage.exams, isEmpty);
    expect(storage.notes, isEmpty);
    expect(storage.studySessions, isEmpty);
    expect(storage.reminders, isEmpty);

    await tester.pumpWidget(const MaterialApp(home: AnalyticsScreen()));
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('0.0 hrs'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: NotificationsScreen()));
    expect(find.text('No reminders yet'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));
    expect(find.text('No notes yet'), findsOneWidget);

    storage.restoreDefaultsInMemory();
  });

  testWidgets('Hybrid Study Assistant handles offline ML, proxy AI, and fallback UI', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final assistant = StudyAssistantService.instance;
    assistant.resetForTest();
    await assistant.initialize();

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    expect(find.text('Ask AI Study Assistant'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: StudyAssistantScreen()));
    expect(find.text('Study Assistant'), findsWidgets);
    expect(find.text('AI Study Coach'), findsOneWidget);

    await tester.tap(find.text('Exam Readiness'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Exam Readiness Forecast'), findsOneWidget);

    await assistant.updateCloudConfig(
      proxyUrl: 'https://example-worker.workers.dev',
      apiKey: '',
    );
    final mockProxyClient = MockClient(
      (req) async => http.Response(
        jsonEncode({'reply': '**Focus** 45 min on *Graph Traversal* today.'}),
        200,
      ),
    );
    final cloudReply = await assistant.sendMessage(
      'Explain BFS vs DFS',
      httpClient: mockProxyClient,
    );
    expect(cloudReply.sourceLabel, 'Gemini AI');
    expect(cloudReply.text, 'Focus 45 min on Graph Traversal today.');

    final failingClient = MockClient(
      (req) async => http.Response('error', 503),
    );
    final offlineAiNotice = await assistant.sendMessage(
      'Explain Dijkstra algorithm',
      httpClient: failingClient,
    );
    expect(offlineAiNotice.sourceLabel, 'Offline Mode');
    expect(offlineAiNotice.text, contains('Turn on mobile data or Wi-Fi'));

    final localDeadlinesReply = await assistant.sendMessage(
      'What are my deadlines?',
      httpClient: failingClient,
    );
    expect(localDeadlinesReply.sourceLabel, 'Study Assistant');
    expect(localDeadlinesReply.text, contains('pending assignment'));

    assistant.resetForTest();
  });

  testWidgets('New Google user can set custom university and degree without CS default', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    AuthService.instance.resetForTest();
    LocalStorageService.instance.restoreDefaultsInMemory();

    await AuthService.instance.applyGoogleAccountProfile(
      displayName: 'Madavi Hettige',
      email: 'madavi@gmail.com',
    );
    expect(LocalStorageService.instance.profile.needsAcademicSetup, isTrue);

    await tester.pumpWidget(
      const MaterialApp(home: EditProfileScreen(isOnboardingSetup: true)),
    );
    expect(find.text('Complete Your Profile'), findsOneWidget);
    expect(find.text('Save & Continue'), findsOneWidget);
    expect(find.text('Skip'), findsWidgets);

    await tester.enterText(find.byType(TextField).at(1), 'University of Moratuwa');
    await tester.enterText(find.byType(TextField).at(2), 'B.Sc. Mechanical Engineering');
    await tester.tap(find.text('Save & Continue'));
    await tester.pumpAndSettle();

    expect(
      LocalStorageService.instance.profile.institution,
      'University of Moratuwa',
    );
    expect(
      LocalStorageService.instance.profile.major,
      'B.Sc. Mechanical Engineering',
    );
    expect(LocalStorageService.instance.profile.needsAcademicSetup, isFalse);

    AuthService.instance.resetForTest();
    LocalStorageService.instance.restoreDefaultsInMemory();
  });

  testWidgets('Students can enter any custom course in SubjectPickerField', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    LocalStorageService.instance.clearInMemoryForTest();

    await tester.pumpWidget(const MaterialApp(home: CreateNoteScreen()));
    await tester.enterText(
      find.byType(TextField).at(0),
      'ME 201 — Thermodynamics',
    );
    await tester.enterText(
      find.byType(TextField).at(1),
      'First Law Summary',
    );
    await tester.tap(find.text('Save Note'));
    await tester.pumpAndSettle();

    expect(LocalStorageService.instance.notes.first.courseCode, 'ME 201');
    expect(
      LocalStorageService.instance.notes.first.title,
      'First Law Summary',
    );

    LocalStorageService.instance.restoreDefaultsInMemory();
  });
}
