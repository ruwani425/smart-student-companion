import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../services/study_assistant_service.dart';
import '../assignments/assignments_screen.dart';
import '../exams/exams_screen.dart';
import '../notes/notes_screen.dart';
import '../profile/analytics_screen.dart';
import '../study_planner/study_planner_main_screen.dart';
import '../timetable/timetable_screen.dart';

class StudyAssistantScreen extends StatefulWidget {
  const StudyAssistantScreen({super.key});

  @override
  State<StudyAssistantScreen> createState() => _StudyAssistantScreenState();
}

class _StudyAssistantScreenState extends State<StudyAssistantScreen> {
  static const List<String> _quickPrompts = [
    'My Deadlines',
    'ML Exam Forecast',
    'My Classes',
    'Study Plan',
    'My Notes',
  ];

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    StudyAssistantService.instance.ensureWelcomeMessage();
    StudyAssistantService.instance.initialize();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendPrompt([String? preset]) async {
    final text = (preset ?? _inputController.text).trim();
    if (text.isEmpty || _isSending) return;
    if (preset == null) {
      _inputController.clear();
    }

    setState(() => _isSending = true);
    _scrollToBottom();

    await StudyAssistantService.instance.sendMessage(text);
    if (!mounted) return;
    setState(() => _isSending = false);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  void _navigateTarget(AssistantRouteTarget target) {
    final Widget screen;
    switch (target) {
      case AssistantRouteTarget.assignments:
        screen = const AssignmentsScreen();
        break;
      case AssistantRouteTarget.timetable:
        screen = const TimetableScreen();
        break;
      case AssistantRouteTarget.exams:
        screen = const ExamsScreen();
        break;
      case AssistantRouteTarget.notes:
        screen = const NotesScreen();
        break;
      case AssistantRouteTarget.studyPlanner:
        screen = const StudyPlannerMainScreen();
        break;
      case AssistantRouteTarget.analytics:
        screen = const AnalyticsScreen();
        break;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _openAiSetupSheet() async {
    final service = StudyAssistantService.instance;
    final proxyController = TextEditingController(text: service.activeProxyUrl);
    final keyController = TextEditingController(text: service.activeApiKey);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = ctx.isDark;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: ctx.surfaceColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(top: BorderSide(color: ctx.borderColor)),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: ctx.borderColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          color: ctx.primaryColor,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Hybrid AI Setup',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: ctx.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: Icon(
                            Icons.close_rounded,
                            color: ctx.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Offline ML & schedule answers always work locally. Optionally add your Cloudflare Worker Proxy URL (recommended) or a personal Gemini API key stored only on this device.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: ctx.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Cloudflare Gemini Proxy URL (Recommended)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: ctx.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: proxyController,
                      style: TextStyle(fontSize: 14, color: ctx.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'https://your-study-bot.workers.dev',
                        hintStyle: TextStyle(color: ctx.textSecondary),
                        filled: true,
                        fillColor: isDark
                            ? AppColors.darkBackground
                            : AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: ctx.borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: ctx.borderColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Or Personal Gemini API Key (Device-Only)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: ctx.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: keyController,
                      obscureText: true,
                      style: TextStyle(fontSize: 14, color: ctx.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Paste key or leave blank for Offline ML',
                        hintStyle: TextStyle(color: ctx.textSecondary),
                        filled: true,
                        fillColor: isDark
                            ? AppColors.darkBackground
                            : AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: ctx.borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: ctx.borderColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              await service.updateCloudConfig(
                                proxyUrl: '',
                                apiKey: '',
                              );
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: ctx.borderColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: Text(
                              'Offline Only',
                              style: TextStyle(
                                color: ctx.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await service.updateCloudConfig(
                                proxyUrl: proxyController.text,
                                apiKey: keyController.text,
                              );
                              if (ctx.mounted) {
                                Navigator.pop(ctx);
                              }
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    service.isCloudAiConfigured
                                        ? 'Hybrid Gemini + ML mode enabled'
                                        : 'Using Offline ML Assistant',
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: const Text(
                              'Save Config',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    proxyController.dispose();
    keyController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = StudyAssistantService.instance;
    final isDark = context.isDark;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final messages = service.messages;
        return Scaffold(
          backgroundColor: context.bgColor,
          appBar: AppBar(
            backgroundColor: context.bgColor,
            elevation: 0,
            scrolledUnderElevation: 0,
            leadingWidth: 60,
            titleSpacing: 4,
            leading: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Center(
                child: CircularIconButton(
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Study Assistant',
                  style: TextStyle(
                    color: context.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  service.modeLabel,
                  style: TextStyle(
                    color: context.primaryColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Hybrid AI Setup',
                onPressed: _openAiSetupSheet,
                icon: Icon(
                  Icons.tune_rounded,
                  color: context.primaryColor,
                  size: 21,
                ),
              ),
              IconButton(
                tooltip: 'Clear Chat',
                onPressed: service.clearChat,
                icon: Icon(
                  Icons.refresh_rounded,
                  color: context.textSecondary,
                  size: 21,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    itemCount: messages.length + (_isSending ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isSending && index == messages.length) {
                        return _buildTypingBubble(context, isDark);
                      }
                      return _buildMessageBubble(
                        context,
                        messages[index],
                        isDark,
                      );
                    },
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _quickPrompts.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final prompt = _quickPrompts[index];
                      return ActionChip(
                        label: Text(
                          prompt,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: context.primaryColor,
                          ),
                        ),
                        backgroundColor: isDark
                            ? AppColors.primaryLight.withValues(alpha: 0.14)
                            : AppColors.primarySurface,
                        side: BorderSide(
                          color: isDark
                              ? AppColors.primaryLight.withValues(alpha: 0.3)
                              : const Color(0xFFDAD7FF),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        onPressed: () => _sendPrompt(prompt),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    border: Border(top: BorderSide(color: context.borderColor)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendPrompt(),
                          style: TextStyle(
                            fontSize: 14.5,
                            color: context.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Ask about deadlines, exams, ML score...',
                            hintStyle: TextStyle(
                              color: context.textSecondary,
                              fontSize: 14,
                            ),
                            filled: true,
                            fillColor: context.bgColor,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(color: context.borderColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(color: context.borderColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(
                                color: context.primaryColor,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 46,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: _isSending ? null : () => _sendPrompt(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.zero,
                            elevation: 0,
                            shape: const CircleBorder(),
                          ),
                          child: const Icon(Icons.send_rounded, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessageBubble(
    BuildContext context,
    ChatMessage msg,
    bool isDark,
  ) {
    final isUser = msg.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.84,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : context.surfaceColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          border: isUser ? null : Border.all(color: context.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 14,
                    color: context.primaryColor,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    msg.sourceLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: context.primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            Text(
              msg.text,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: isUser ? Colors.white : context.textPrimary,
              ),
            ),
            if (!isUser &&
                msg.actionTarget != null &&
                msg.actionLabel != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _navigateTarget(msg.actionTarget!),
                icon: Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: context.primaryColor,
                ),
                label: Text(
                  msg.actionLabel!,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: context.primaryColor,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  side: BorderSide(
                    color: context.primaryColor.withValues(alpha: 0.4),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTypingBubble(BuildContext context, bool isDark) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: context.primaryColor,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Thinking...',
              style: TextStyle(
                fontSize: 13.5,
                color: context.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
