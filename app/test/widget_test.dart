import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snaplingua/app/data/models/learning_word_model.dart';
import 'package:snaplingua/app/modules/auth/login_view.dart';
import 'package:snaplingua/app/modules/auth/register_view.dart';
import 'package:snaplingua/app/modules/auth/survey_view.dart';
import 'package:snaplingua/app/modules/camera_detection/camera_view.dart';
import 'package:snaplingua/app/modules/camera_detection/detection_result_view.dart';
import 'package:snaplingua/app/modules/home/home_view.dart';
import 'package:snaplingua/app/modules/home/notifications_view.dart';
import 'package:snaplingua/app/modules/home/shop_view.dart';
import 'package:snaplingua/app/modules/home/streak_view.dart';
import 'package:snaplingua/app/modules/learning_session/learn_round1_preview_view.dart';
import 'package:snaplingua/app/modules/learning_session/learn_round2_flashcard_view.dart';
import 'package:snaplingua/app/modules/learning_session/quiz_view.dart';
import 'package:snaplingua/app/modules/learning_session/session_summary_view.dart';
import 'package:snaplingua/app/modules/onboarding/onboarding_view.dart';
import 'package:snaplingua/app/modules/profile/change_password_view.dart';
import 'package:snaplingua/app/modules/profile/daily_goal_view.dart';
import 'package:snaplingua/app/modules/profile/edit_profile_view.dart';
import 'package:snaplingua/app/modules/profile/profile_view.dart';
import 'package:snaplingua/app/modules/profile/settings_view.dart';

void main() {
  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets(
      'OnboardingView swipes across 3 pages and shows auth buttons on last page',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(const MaterialApp(home: OnboardingView()));
    await tester.pumpAndSettle();

    expect(find.text('Chụp ảnh'), findsOneWidget);
    expect(find.text('học từ vựng'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsNothing);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('Học tập'), findsOneWidget);
    expect(find.text('mọi lúc, mọi nơi'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('Học cùng nhau'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsOneWidget);
    expect(find.text('Đăng ký'), findsOneWidget);

    await tester.tap(find.byType(GestureDetector).first);
    await tester.pumpAndSettle();
    expect(find.text('Chụp ảnh'), findsOneWidget);
  });

  testWidgets('LoginView renders fields, links, and navigates to RegisterView',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(const MaterialApp(home: LoginView()));
    await tester.pumpAndSettle();

    expect(find.text('Snaplingua'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Mật khẩu'), findsOneWidget);
    expect(find.text('Quên mật khẩu?'), findsOneWidget);
    expect(find.text('Đăng ký ngay!'), findsOneWidget);

    await tester.ensureVisible(find.text('Đăng ký ngay!'));
    await tester.tap(find.text('Đăng ký ngay!'));
    await tester.pumpAndSettle();

    expect(find.text('Tạo tài khoản'), findsOneWidget);
  });

  testWidgets('RegisterView enables button only when inputs match and opens SurveyView',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(const MaterialApp(home: RegisterView()));
    await tester.pumpAndSettle();

    final buttonFinder = find.widgetWithText(ElevatedButton, 'Đăng ký');
    expect(tester.widget<ElevatedButton>(buttonFinder).onPressed, isNull);

    await tester.enterText(find.widgetWithText(TextField, 'Email'), 'a@b.com');
    await tester.enterText(find.widgetWithText(TextField, 'Mật khẩu'), '123456');
    await tester.enterText(
      find.widgetWithText(TextField, 'Nhập lại mật khẩu'),
      '654321',
    );
    await tester.pump();
    expect(find.text('Mật khẩu nhập lại chưa khớp.'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(buttonFinder).onPressed, isNull);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nhập lại mật khẩu'),
      '123456',
    );
    await tester.pump();
    expect(tester.widget<ElevatedButton>(buttonFinder).onPressed, isNotNull);

    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();
    expect(find.text('Đăng ký thành công!'), findsOneWidget);
  });

  testWidgets('SurveyView walks through steps 1 to 4 and completes',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    SurveyResult? captured;
    await tester.pumpWidget(
      MaterialApp(
        home: SurveyView(onComplete: (result) => captured = result),
      ),
    );
    await tester.pumpAndSettle();

    // Step 1
    expect(find.text('Đăng ký thành công!'), findsOneWidget);
    final nextBtn = find.widgetWithText(ElevatedButton, 'Tiếp tục');
    expect(tester.widget<ElevatedButton>(nextBtn).onPressed, isNull);

    await tester.enterText(find.widgetWithText(TextField, 'Tên của bạn'), 'Linh');
    await tester.pump();
    await tester.tap(find.text('Nữ'));
    await tester.pump();
    await tester.tap(nextBtn);
    await tester.pumpAndSettle();

    // Step 2
    expect(find.text('Học tập'), findsOneWidget);
    await tester.tap(find.text('Học tập'));
    await tester.pump();
    await tester.tap(nextBtn);
    await tester.pumpAndSettle();

    // Step 3
    expect(find.text('15 phút/ngày'), findsOneWidget);
    await tester.tap(find.text('15 phút/ngày'));
    await tester.pump();
    await tester.tap(nextBtn);
    await tester.pumpAndSettle();

    // Step 4
    expect(find.text('Học thôi nào!'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Bắt đầu'));
    await tester.pump();

    expect(captured, isNotNull);
    expect(captured!.name, 'Linh');
    expect(captured!.gender, 'Nữ');
    expect(captured!.goal, 'Học tập');
    expect(captured!.dailyTime, '15 phút/ngày');
  });

  testWidgets('HomeView renders learning cards, quests, and bottom navigation',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(const MaterialApp(home: HomeView()));
    await tester.pumpAndSettle();

    expect(find.text('160'), findsOneWidget);
    expect(find.text('Gửi ảnh\nhọc ngay từ mới!'), findsOneWidget);
    expect(find.text('Học từ mới'), findsOneWidget);
    expect(find.text('Ôn tập ngay'), findsOneWidget);
    expect(find.text('Nhiệm vụ'), findsOneWidget);
    expect(find.text('Nhiệm vụ hằng ngày'), findsOneWidget);
    expect(find.text('Lưu 5 từ mới qua hình ảnh'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
  });

  testWidgets('HomeView updates progress bars from repository JSON data',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    final HomeDashboardData dbSnapshot = HomeDashboardData.fromJson({
      'coins': 250,
      'gems': 5,
      'streak': 21,
      'new_learned': 12,
      'new_target': 15,
      'review_done': 0,
      'review_due': 0,
      'monthly_quest': {
        'id': 'monthly_oct',
        'title': 'Nhiệm vụ\ntháng Mười',
        'current': 20,
        'target': 20,
      },
      'daily_quests': [
        {
          'id': 'q1',
          'title': 'Lưu 5 từ mới qua hình ảnh',
          'current': 5,
          'target': 5,
        },
        {
          'id': 'q2',
          'title': 'Ôn tập 20 từ vựng',
          'current': 5,
          'target': 20,
        },
      ],
    });

    await tester.pumpWidget(
      MaterialApp(
        home: HomeView(
          userId: 2,
          repository: MockHomeRepository(data: dbSnapshot),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('250'), findsOneWidget);
    expect(find.text('12/15'), findsOneWidget);
    expect(find.text('0/0'), findsOneWidget);
    expect(find.text('Nhiệm vụ\ntháng Mười'), findsOneWidget);
    expect(find.text('100%'), findsNWidgets(2));
    expect(find.text('25%'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
  });

  testWidgets('ShopView displays inventory and updates balance after purchase',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: ShopView(repository: MockShopRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cửa hàng'), findsOneWidget);
    expect(find.text('Vật phẩm của tôi'), findsOneWidget);
    expect(find.text('Mua ngay'), findsOneWidget);
    expect(find.text('Sticker OK'), findsOneWidget);
    expect(find.text('Sticker yêu'), findsOneWidget);
    expect(find.text('160'), findsOneWidget);
    expect(find.text('x0'), findsNWidgets(2));
    expect(find.text('x1'), findsOneWidget);

    // Buy Vây tăng tốc (150 vảy) -> scales 160 -> 10, quantity x0 -> x1
    await tester.tap(find.text('Nhân đôi XP nhận được trong 15 phút'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Mua ngay'));
    await tester.pumpAndSettle();

    expect(find.text('10'), findsOneWidget);
    expect(find.text('x1'), findsNWidgets(2));
  });

  testWidgets('StreakView renders stats, calendar, and switches months',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(const MaterialApp(home: StreakView()));
    await tester.pumpAndSettle();

    expect(find.text('Streak'), findsOneWidget);
    expect(find.text('ngày streak!'), findsOneWidget);
    expect(find.text('tháng 8 năm 2025'), findsOneWidget);
    expect(find.text('ngày học'), findsOneWidget);
    expect(find.text('số đá băng\nđã dùng'), findsOneWidget);
    expect(find.text('15'), findsNWidgets(3)); // hero + stat card + day 15
    expect(find.text('5'), findsNWidgets(2)); // freeze card + day 5

    await tester.tap(find.byTooltip('Tháng sau'));
    await tester.pumpAndSettle();
    expect(find.text('tháng 9 năm 2025'), findsOneWidget);
  });

  testWidgets('NotificationsView renders cards and toggles follow back',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: NotificationsView(
          repository: MockNotificationRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Thông báo'), findsOneWidget);
    expect(find.text('Đức Phúc'), findsOneWidget);
    expect(find.text('Theo dõi lại'), findsOneWidget);
    expect(
      find.text('Chúc mừng bạn đã được\n14 ngày streak!'),
      findsOneWidget,
    );
    expect(
      find.text('Chúc mừng thăng hạng\nRank 7: Đảo Băng Lam'),
      findsOneWidget,
    );
    expect(
      find.text('Chúc mừng bạn đã đạt\nTop 1 Rank 6!'),
      findsOneWidget,
    );

    await tester.tap(find.text('Theo dõi lại'));
    await tester.pumpAndSettle();
    expect(find.text('Đang theo dõi'), findsOneWidget);
  });

  testWidgets('DetectionResultView toggles selection, assigns bulk topic, and saves',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    List<DetectedObject>? savedWords;
    await tester.pumpWidget(
      MaterialApp(
        home: DetectionResultView(
          onSaveWords: (words) => savedWords = words,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kết quả nhận diện'), findsOneWidget);
    expect(find.text('giraffe 0.96'), findsOneWidget);
    expect(find.text('zebra 0.94'), findsOneWidget);
    expect(find.text('/dʒəˈrɑːf/: hươu cao cổ'), findsOneWidget);
    expect(find.text("/'zebrə/: ngựa vằn"), findsOneWidget);

    // Select giraffe card too
    await tester.tap(find.text('/dʒəˈrɑːf/: hươu cao cổ'));
    await tester.pump();

    // Assign topic for all
    await tester.tap(find.text('chọn chủ đề').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('thiên nhiên'));
    await tester.pumpAndSettle();

    // Save selected words
    await tester.tap(find.text('Lưu từ vựng'));
    await tester.pump();

    expect(savedWords, isNotNull);
    expect(savedWords!.length, 2);
    expect(savedWords!.every((w) => w.topic == 'thiên nhiên'), isTrue);
  });

  testWidgets('CameraView runs detection service and opens DetectionResultView',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(
      const MaterialApp(
        home: CameraView(
          detectionService: MockYoloDetectionService(
            simulatedDelay: Duration.zero,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.camera_alt_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Kết quả nhận diện'), findsOneWidget);
    expect(find.text('giraffe 0.96'), findsOneWidget);
  });

  testWidgets('LearnRound1PreviewView enables button on last word and opens Round 2',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    const twoWords = [
      LearningWord(
        word: 'Zebra',
        ipa: "/'zebrə/",
        meaningVi: 'Ngựa vằn',
        exampleEn: 'The zebra has black and white stripes.',
      ),
      LearningWord(
        word: 'Tiger',
        ipa: "/'taɪɡə(r)/",
        meaningVi: 'Hổ',
        exampleEn: 'The tiger lives in the jungle.',
      ),
    ];

    await tester.pumpWidget(
      const MaterialApp(home: LearnRound1PreviewView(words: twoWords)),
    );
    await tester.pumpAndSettle();

    expect(find.text('1/2'), findsOneWidget);
    final btn = find.widgetWithText(ElevatedButton, 'Kiểm tra lại bằng Flashcard');
    expect(tester.widget<ElevatedButton>(btn).onPressed, isNull);

    await tester.tap(find.byTooltip('Từ tiếp theo'));
    await tester.pumpAndSettle();
    expect(find.text('2/2'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(btn).onPressed, isNotNull);

    await tester.tap(btn);
    await tester.pumpAndSettle();
    expect(find.text('Chưa nhớ'), findsOneWidget);
    expect(find.text('Đã nhớ'), findsOneWidget);
  });

  testWidgets('LearnRound2FlashcardView flips card and advances to Round 3 intro',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    const oneWord = [
      LearningWord(
        word: 'Zebra',
        ipa: "/'zebrə/",
        meaningVi: 'Ngựa vằn',
        exampleEn: 'The zebra has black and white stripes.',
      ),
    ];

    await tester.pumpWidget(
      const MaterialApp(home: LearnRound2FlashcardView(words: oneWord)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Zebra'), findsOneWidget);
    await tester.tap(find.text('Zebra'));
    await tester.pumpAndSettle();
    expect(find.text('Ngựa vằn'), findsOneWidget);

    await tester.tap(find.text('Đã nhớ'));
    await tester.pumpAndSettle();
    expect(find.text('Kiểm tra\nlần cuối nhé!'), findsOneWidget);
  });

  testWidgets('QuizView checks MCQ answer and SessionSummaryView shows rewards',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    int? accuracy;
    await tester.pumpWidget(
      MaterialApp(
        home: QuizView(
          questions: const [
            QuizQuestion.mcq(
              word: 'Accommodation',
              ipa: '/əˌkɑːməˈdeɪʃən/',
              options: ['Chỗ ở', 'Đồ uống', 'Thế giới', 'Chắc chắn'],
              correctIndex: 0,
            ),
          ],
          onFinish: (score) => accuracy = score,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chỗ ở'));
    await tester.pump();
    await tester.tap(find.text('Kiểm tra'));
    await tester.pumpAndSettle();
    expect(find.text('Chính xác!'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục'));
    await tester.pump();
    expect(accuracy, 100);

    await tester.pumpWidget(
      const MaterialApp(home: SessionSummaryView()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bạn đã trả lời đúng 85%'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    expect(find.text('ngọc băng'), findsOneWidget);
    expect(find.text('sticker\ntháng 9'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    expect(find.text('x15'), findsOneWidget);
    expect(find.text('vảy'), findsOneWidget);
  });

  testWidgets('ProfileView displays user stats, overview cards, and post grid',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(const MaterialApp(home: ProfileView()));
    await tester.pumpAndSettle();

    expect(find.text('Khánh Huyền'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('400'), findsOneWidget);
    expect(find.text('981'), findsOneWidget);
    expect(find.text('Tổng quan'), findsOneWidget);
    expect(find.text('Igloo Vàng'), findsOneWidget);
    expect(find.text('17'), findsOneWidget);
    expect(find.text('Câu lạc bộ từ vựng'), findsOneWidget);
    expect(find.text('426'), findsOneWidget);
    expect(find.text('Các bài đăng gần đây'), findsOneWidget);
  });

  testWidgets('SettingsView navigates to goal, edit profile, and change password',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();

    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.text('Mục tiêu'), findsOneWidget);
    expect(find.text('Cập nhật hồ sơ'), findsOneWidget);
    expect(find.text('Đổi mật khẩu'), findsOneWidget);
    expect(find.text('ĐĂNG XUẤT'), findsOneWidget);

    await tester.tap(find.text('Mục tiêu'));
    await tester.pumpAndSettle();
    expect(find.text('Số từ vựng học mỗi ngày:'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
  });

  testWidgets('EditProfileView and ChangePasswordView validate inputs',
      (WidgetTester tester) async {
    setMobileViewport(tester);

    int? savedNewGoal;
    int? savedReviewGoal;
    await tester.pumpWidget(
      MaterialApp(
        home: DailyGoalView(
          onSave: (n, r) {
            savedNewGoal = n;
            savedReviewGoal = r;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cập nhật'));
    await tester.pump();
    expect(savedNewGoal, 15);
    expect(savedReviewGoal, 30);

    String? savedName;
    await tester.pumpWidget(
      MaterialApp(home: EditProfileView(onSave: (name) => savedName = name)),
    );
    await tester.pumpAndSettle();
    expect(find.text('THAY ẢNH ĐẠI DIỆN'), findsOneWidget);
    await tester.tap(find.text('Cập nhật'));
    await tester.pump();
    expect(savedName, 'Khánh Huyền');

    await tester.pumpWidget(const MaterialApp(home: ChangePasswordView()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cập nhật'));
    await tester.pump();
    expect(find.text('Vui lòng điền đầy đủ thông tin.'), findsOneWidget);
  });
}
