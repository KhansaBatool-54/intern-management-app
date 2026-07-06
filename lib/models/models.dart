// ─── Announcement Model ───────────────────────────────────────────────────────
class AnnouncementModel {
  final String id;
  final String title;
  final String message;
  final String audience;
  final String publishedAt;
  final String publishedBy;
  final String status; // 'published', 'draft', 'scheduled'
  final int views;
  final List<String> attachments;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.message,
    required this.audience,
    required this.publishedAt,
    required this.publishedBy,
    required this.status,
    required this.views,
    this.attachments = const [],
  });
}

// ─── Intern Model ─────────────────────────────────────────────────────────────
class InternModel {
  final String id;
  final String name;
  final String role;
  final String department;
  final String email;
  final String phone;
  final String joinDate;
  final String endDate;
  final int tasksCompleted;
  final int tasksPending;
  final double checkInPercentage;
  final String avatar;
  final String status; // 'Active', 'Inactive', 'Completed'
  final String supervisor;
  final List<String> skills;
  final String project;

  InternModel({
    required this.id,
    required this.name,
    required this.role,
    required this.department,
    required this.email,
    required this.phone,
    required this.joinDate,
    required this.endDate,
    required this.tasksCompleted,
    required this.tasksPending,
    required this.checkInPercentage,
    required this.avatar,
    required this.status,
    required this.supervisor,
    required this.skills,
    required this.project,
  });
}

// ─── Activity Model ───────────────────────────────────────────────────────────
class RecentActivity {
  final String name;
  final String action;
  final String time;
  final String avatar;
  final String type;

  RecentActivity({
    required this.name,
    required this.action,
    required this.time,
    required this.avatar,
    required this.type,
  });
}

// ─── All Dummy Data ───────────────────────────────────────────────────────────
class AppData {
  static List<AnnouncementModel> announcements = [
    AnnouncementModel(
      id: 'a1',
      title: 'Welcome to Q2 Internship Batch!',
      message: 'We are excited to welcome all new interns. Please report to HR on Monday 9AM for orientation.',
      audience: 'All Interns',
      publishedAt: 'Apr 28, 2026 · 10:00 AM',
      publishedBy: 'Muhammad Admin',
      status: 'published',
      views: 94,
      attachments: ['orientation_guide.pdf'],
    ),
    AnnouncementModel(
      id: 'a2',
      title: 'Monthly Performance Review — May',
      message: 'All managers are required to submit intern performance evaluations by May 5th.',
      audience: 'Managers Only',
      publishedAt: 'Apr 25, 2026 · 2:30 PM',
      publishedBy: 'Muhammad Admin',
      status: 'published',
      views: 12,
    ),
    AnnouncementModel(
      id: 'a3',
      title: 'Office Closed — Eid Holiday',
      message: 'The office will remain closed from April 30 to May 3. Work from home is allowed.',
      audience: 'All Interns',
      publishedAt: 'Apr 22, 2026 · 9:00 AM',
      publishedBy: 'Muhammad Admin',
      status: 'published',
      views: 128,
    ),
    AnnouncementModel(
      id: 'a4',
      title: 'New Project Kick-off: Mobile App v2',
      message: 'The Mobile App v2 project starts next week. Please check your assignment emails.',
      audience: 'Specific Interns',
      publishedAt: 'Apr 20, 2026 · 11:15 AM',
      publishedBy: 'Muhammad Admin',
      status: 'published',
      views: 31,
      attachments: ['project_brief.pdf', 'timeline.xlsx'],
    ),
    AnnouncementModel(
      id: 'a5',
      title: 'Flutter Workshop — Internal Training',
      message: 'A Flutter workshop will be held on May 10. Registration mandatory for dev interns.',
      audience: 'Custom Group',
      publishedAt: '',
      publishedBy: 'Muhammad Admin',
      status: 'draft',
      views: 0,
    ),
  ];

  static List<InternModel> interns = [
    InternModel(
      id: 'i1', name: 'Aisha Khan', role: 'UI/UX Designer',
      department: 'Design', email: 'aisha.khan@intern.com',
      phone: '+92 300 1234567', joinDate: 'Jan 15, 2026', endDate: 'Jul 15, 2026',
      tasksCompleted: 24, tasksPending: 3, checkInPercentage: 97.5,
      avatar: 'AK', status: 'Active', supervisor: 'Ali Hassan',
      skills: ['Figma', 'Adobe XD', 'Prototyping', 'User Research'],
      project: 'Mobile App v2',
    ),
    InternModel(
      id: 'i2', name: 'Bilal Ahmed', role: 'Flutter Developer',
      department: 'Engineering', email: 'bilal.ahmed@intern.com',
      phone: '+92 301 2345678', joinDate: 'Jan 15, 2026', endDate: 'Jul 15, 2026',
      tasksCompleted: 21, tasksPending: 5, checkInPercentage: 95.0,
      avatar: 'BA', status: 'Active', supervisor: 'Sara Lead',
      skills: ['Flutter', 'Dart', 'Firebase', 'REST APIs'],
      project: 'Mobile App v2',
    ),
    InternModel(
      id: 'i3', name: 'Sara Malik', role: 'Backend Developer',
      department: 'Engineering', email: 'sara.malik@intern.com',
      phone: '+92 302 3456789', joinDate: 'Feb 1, 2026', endDate: 'Aug 1, 2026',
      tasksCompleted: 19, tasksPending: 4, checkInPercentage: 93.5,
      avatar: 'SM', status: 'Active', supervisor: 'Ali Hassan',
      skills: ['Node.js', 'MongoDB', 'Express', 'Docker'],
      project: 'Admin Dashboard',
    ),
    InternModel(
      id: 'i4', name: 'Fatima Noor', role: 'QA Engineer',
      department: 'Quality', email: 'fatima.noor@intern.com',
      phone: '+92 303 4567890', joinDate: 'Feb 1, 2026', endDate: 'Aug 1, 2026',
      tasksCompleted: 18, tasksPending: 2, checkInPercentage: 91.0,
      avatar: 'FN', status: 'Active', supervisor: 'Zara QA',
      skills: ['Selenium', 'Postman', 'JIRA', 'Test Planning'],
      project: 'Mobile App v2',
    ),
    InternModel(
      id: 'i5', name: 'Usman Ali', role: 'DevOps Intern',
      department: 'Engineering', email: 'usman.ali@intern.com',
      phone: '+92 304 5678901', joinDate: 'Mar 1, 2026', endDate: 'Sep 1, 2026',
      tasksCompleted: 15, tasksPending: 6, checkInPercentage: 88.5,
      avatar: 'UA', status: 'Active', supervisor: 'Ali Hassan',
      skills: ['AWS', 'CI/CD', 'Docker', 'Linux'],
      project: 'Infrastructure',
    ),
    InternModel(
      id: 'i6', name: 'Hassan Raza', role: 'React Developer',
      department: 'Engineering', email: 'hassan.raza@intern.com',
      phone: '+92 305 6789012', joinDate: 'Mar 1, 2026', endDate: 'Sep 1, 2026',
      tasksCompleted: 12, tasksPending: 8, checkInPercentage: 85.0,
      avatar: 'HR', status: 'Active', supervisor: 'Sara Lead',
      skills: ['React', 'JavaScript', 'TypeScript', 'CSS'],
      project: 'Admin Dashboard',
    ),
    InternModel(
      id: 'i7', name: 'Zainab Hussain', role: 'Data Analyst',
      department: 'Analytics', email: 'zainab.h@intern.com',
      phone: '+92 306 7890123', joinDate: 'Jan 15, 2026', endDate: 'Apr 15, 2026',
      tasksCompleted: 20, tasksPending: 0, checkInPercentage: 99.0,
      avatar: 'ZH', status: 'Completed', supervisor: 'Data Head',
      skills: ['Python', 'Pandas', 'Tableau', 'SQL'],
      project: 'Analytics Platform',
    ),
    InternModel(
      id: 'i8', name: 'Omar Sheikh', role: 'iOS Developer',
      department: 'Engineering', email: 'omar.sheikh@intern.com',
      phone: '+92 307 8901234', joinDate: 'Apr 1, 2026', endDate: 'Oct 1, 2026',
      tasksCompleted: 5, tasksPending: 10, checkInPercentage: 78.0,
      avatar: 'OS', status: 'Inactive', supervisor: 'Sara Lead',
      skills: ['Swift', 'SwiftUI', 'Xcode'],
      project: 'iOS App',
    ),
  ];

  static List<RecentActivity> activities = [
    RecentActivity(name: 'Aisha Khan', action: 'Completed task "UI Design Review"', time: '2 min ago', avatar: 'AK', type: 'task'),
    RecentActivity(name: 'Bilal Ahmed', action: 'Checked in at 09:02 AM', time: '1 hr ago', avatar: 'BA', type: 'checkin'),
    RecentActivity(name: 'Sara Malik', action: 'Submitted project report', time: '2 hr ago', avatar: 'SM', type: 'project'),
    RecentActivity(name: 'Usman Ali', action: 'Marked as Late check-in', time: '3 hr ago', avatar: 'UA', type: 'checkin'),
    RecentActivity(name: 'Fatima Noor', action: 'Started task "API Integration"', time: '4 hr ago', avatar: 'FN', type: 'task'),
    RecentActivity(name: 'Hassan Raza', action: 'Joined project "Mobile App"', time: '5 hr ago', avatar: 'HR', type: 'project'),
  ];
}