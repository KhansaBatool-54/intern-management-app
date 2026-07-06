import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/common_widgets.dart';

class AnnouncementScreen extends StatefulWidget {
  const AnnouncementScreen({super.key});

  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}

class _AnnouncementScreenState extends State<AnnouncementScreen> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  int _selectedAudience = 0;
  int _scheduleMode = 0;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final List<String> _attachedFiles = [];
  bool _isPublishing = false;

  final List<Map<String, dynamic>> _audienceOptions = [
    {'title': 'All Interns', 'subtitle': 'Send to every intern', 'icon': Icons.groups_rounded},
    {'title': 'Managers Only', 'subtitle': 'Send to team leads', 'icon': Icons.manage_accounts_rounded},
    {'title': 'Specific Interns', 'subtitle': 'Select individuals', 'icon': Icons.person_search_rounded},
    {'title': 'Custom Group', 'subtitle': 'Define your group', 'icon': Icons.group_work_rounded},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  void _mockAttachFile() {
    final mockFiles = ['guidelines_2024.pdf', 'schedule.xlsx', 'intern_policy.docx'];
    setState(() {
      if (_attachedFiles.length < 3) {
        _attachedFiles.add(mockFiles[_attachedFiles.length % mockFiles.length]);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        title: const Text('Create Announcement'),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('Preview',
                style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600)),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.border, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'Announcement Details'),
            const SizedBox(height: 14),
            _label('Title *'),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'Enter announcement title...',
                hintStyle: TextStyle(color: AppTheme.textLight),
                prefixIcon: Icon(Icons.title_rounded, color: AppTheme.textSecondary, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            _label('Message *'),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: AppTheme.border))),
                    child: Row(
                      children: [
                        _fmtBtn(Icons.format_bold, 'Bold'),
                        _fmtBtn(Icons.format_italic, 'Italic'),
                        _fmtBtn(Icons.format_underline, 'Underline'),
                        Container(width: 1, height: 20, color: AppTheme.border,
                            margin: const EdgeInsets.symmetric(horizontal: 4)),
                        _fmtBtn(Icons.format_list_bulleted, 'List'),
                        _fmtBtn(Icons.format_list_numbered, 'Numbered'),
                        Container(width: 1, height: 20, color: AppTheme.border,
                            margin: const EdgeInsets.symmetric(horizontal: 4)),
                        _fmtBtn(Icons.link_rounded, 'Link'),
                      ],
                    ),
                  ),
                  TextField(
                    controller: _messageController,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      hintText: 'Write your announcement message here...',
                      hintStyle: TextStyle(color: AppTheme.textLight, fontSize: 14),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.all(14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const SectionHeader(title: 'Select Audience'),
            const SizedBox(height: 14),
            ...List.generate(_audienceOptions.length, (i) {
              final opt = _audienceOptions[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AudienceCard(
                  title: opt['title'],
                  subtitle: opt['subtitle'],
                  icon: opt['icon'],
                  isSelected: _selectedAudience == i,
                  onTap: () => setState(() => _selectedAudience = i),
                ),
              );
            }),
            const SizedBox(height: 28),
            const SectionHeader(title: 'Schedule'),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                children: [
                  _scheduleRow(0, Icons.send_rounded, 'Publish Now', 'Immediately send to audience'),
                  Container(height: 1, color: AppTheme.divider),
                  _scheduleRow(1, Icons.schedule_rounded, 'Schedule Later', 'Pick a date and time'),
                  if (_scheduleMode == 1) _dateTimePicker(),
                  Container(height: 1, color: AppTheme.divider),
                  _scheduleRow(2, Icons.drafts_rounded, 'Save as Draft', 'Publish later manually'),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const SectionHeader(title: 'Attachments'),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: _mockAttachFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppTheme.primary.withValues(alpha: 0.25), width: 1.5),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.cloud_upload_rounded,
                          color: AppTheme.primary, size: 28),
                    ),
                    const SizedBox(height: 10),
                    const Text('Tap to upload files',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primary,
                            fontSize: 14)),
                    const SizedBox(height: 4),
                    const Text('PDF, DOC, XLSX — max 10MB each',
                        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
            ),
            if (_attachedFiles.isNotEmpty) ...[
              const SizedBox(height: 12),
              ..._attachedFiles.map((f) => _fileChip(f)),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isPublishing ? null : _onPublish,
                icon: _isPublishing
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                      )
                    : const Icon(Icons.campaign_rounded, size: 20),
                label: Text(_isPublishing ? 'Publishing…' : 'Publish Announcement'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  textStyle:
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary));

  Widget _fmtBtn(IconData icon, String tip) => Tooltip(
        message: tip,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 17, color: AppTheme.textSecondary),
          ),
        ),
      );

  Widget _scheduleRow(int index, IconData icon, String title, String subtitle) {
    final isSelected = _scheduleMode == index;
    return GestureDetector(
      onTap: () => setState(() => _scheduleMode = index),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primary.withValues(alpha: 0.1)
                    : AppTheme.divider,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon,
                  color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                  size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.textPrimary)),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppTheme.primary : AppTheme.border,
                  width: isSelected ? 5 : 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateTimePicker() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        color: AppTheme.primary, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      _selectedDate != null
                          ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                          : 'Select date',
                      style: TextStyle(
                          fontSize: 12,
                          color: _selectedDate != null
                              ? AppTheme.textPrimary
                              : AppTheme.textLight,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: _pickTime,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time_rounded,
                        color: AppTheme.primary, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      _selectedTime != null
                          ? _selectedTime!.format(context)
                          : 'Select time',
                      style: TextStyle(
                          fontSize: 12,
                          color: _selectedTime != null
                              ? AppTheme.textPrimary
                              : AppTheme.textLight,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fileChip(String name) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.attach_file_rounded, color: AppTheme.primary, size: 16),
          const SizedBox(width: 8),
          Expanded(
              child: Text(name,
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textPrimary))),
          GestureDetector(
            onTap: () => setState(() => _attachedFiles.remove(name)),
            child: const Icon(Icons.close_rounded,
                color: AppTheme.textLight, size: 16),
          ),
        ],
      ),
    );
  }

  Future<void> _onPublish() async {
    final title   = _titleController.text.trim();
    final message = _messageController.text.trim();

    if (title.isEmpty || message.isEmpty) {
      _showSnack('Please fill in the title and message.', isError: true);
      return;
    }

    setState(() => _isPublishing = true);

    final statusMap = ['published', 'scheduled', 'draft'];
    final audienceTitle = _audienceOptions[_selectedAudience]['title'] as String;

    try {
      await ApiService.instance.createAnnouncement({
        'title':       title,
        'message':     message,
        'audience':    audienceTitle,
        'status':      statusMap[_scheduleMode],
        'attachments': _attachedFiles,
        if (_scheduleMode == 1 && _selectedDate != null)
          'scheduledAt': _selectedDate!.toIso8601String(),
      });

      if (!mounted) return;
      _titleController.clear();
      _messageController.clear();
      setState(() {
        _isPublishing = false;
        _attachedFiles.clear();
        _scheduleMode = 0;
        _selectedAudience = 0;
        _selectedDate = null;
        _selectedTime = null;
      });
      _showSnack('Announcement published successfully!');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPublishing = false);
      _showSnack(e.toString(), isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: Colors.white, size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
        backgroundColor: isError ? AppTheme.danger : AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}