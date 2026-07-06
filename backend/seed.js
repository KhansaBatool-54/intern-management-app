require('dotenv').config();
const mongoose = require('mongoose');
const User = require('./models/User');
const Intern = require('./models/Intern');
const Announcement = require('./models/Announcement');

async function seed() {
  await mongoose.connect(process.env.MONGO_URI);
  console.log('Connected to MongoDB');

  // Clear existing data
  await Promise.all([User.deleteMany(), Intern.deleteMany(), Announcement.deleteMany()]);
  console.log('Cleared existing data');

  // ── Admin user ───────────────────────────────────────────────────────────────
  await User.create({
    name: 'Muhammad Admin',
    email: 'admin@ims.com',
    password: 'admin123',
    role: 'admin',
    avatar: 'MA',
  });
  console.log('✅ Admin user created  →  email: admin@ims.com  |  password: admin123');

  // ── Interns ──────────────────────────────────────────────────────────────────
  await Intern.insertMany([
    {
      name: 'Aisha Khan', role: 'UI/UX Designer', department: 'Design',
      email: 'aisha.khan@intern.com', phone: '+92 300 1234567',
      joinDate: 'Jan 15, 2026', endDate: 'Jul 15, 2026',
      tasksCompleted: 24, tasksPending: 3, checkInPercentage: 97.5,
      avatar: 'AK', status: 'Active', supervisor: 'Ali Hassan',
      skills: ['Figma', 'Adobe XD', 'Prototyping', 'User Research'],
      project: 'Mobile App v2',
    },
    {
      name: 'Bilal Ahmed', role: 'Flutter Developer', department: 'Engineering',
      email: 'bilal.ahmed@intern.com', phone: '+92 301 2345678',
      joinDate: 'Jan 15, 2026', endDate: 'Jul 15, 2026',
      tasksCompleted: 21, tasksPending: 5, checkInPercentage: 95.0,
      avatar: 'BA', status: 'Active', supervisor: 'Sara Lead',
      skills: ['Flutter', 'Dart', 'Firebase', 'REST APIs'],
      project: 'Mobile App v2',
    },
    {
      name: 'Sara Malik', role: 'Backend Developer', department: 'Engineering',
      email: 'sara.malik@intern.com', phone: '+92 302 3456789',
      joinDate: 'Feb 1, 2026', endDate: 'Aug 1, 2026',
      tasksCompleted: 19, tasksPending: 4, checkInPercentage: 93.5,
      avatar: 'SM', status: 'Active', supervisor: 'Ali Hassan',
      skills: ['Node.js', 'MongoDB', 'Express', 'Docker'],
      project: 'Admin Dashboard',
    },
    {
      name: 'Fatima Noor', role: 'QA Engineer', department: 'Quality',
      email: 'fatima.noor@intern.com', phone: '+92 303 4567890',
      joinDate: 'Feb 1, 2026', endDate: 'Aug 1, 2026',
      tasksCompleted: 18, tasksPending: 2, checkInPercentage: 91.0,
      avatar: 'FN', status: 'Active', supervisor: 'Zara QA',
      skills: ['Selenium', 'Postman', 'JIRA', 'Test Planning'],
      project: 'Mobile App v2',
    },
    {
      name: 'Usman Ali', role: 'DevOps Intern', department: 'Engineering',
      email: 'usman.ali@intern.com', phone: '+92 304 5678901',
      joinDate: 'Mar 1, 2026', endDate: 'Sep 1, 2026',
      tasksCompleted: 15, tasksPending: 6, checkInPercentage: 88.5,
      avatar: 'UA', status: 'Active', supervisor: 'Ali Hassan',
      skills: ['AWS', 'CI/CD', 'Docker', 'Linux'],
      project: 'Infrastructure',
    },
    {
      name: 'Hassan Raza', role: 'React Developer', department: 'Engineering',
      email: 'hassan.raza@intern.com', phone: '+92 305 6789012',
      joinDate: 'Mar 1, 2026', endDate: 'Sep 1, 2026',
      tasksCompleted: 12, tasksPending: 8, checkInPercentage: 85.0,
      avatar: 'HR', status: 'Active', supervisor: 'Sara Lead',
      skills: ['React', 'JavaScript', 'TypeScript', 'CSS'],
      project: 'Admin Dashboard',
    },
    {
      name: 'Zainab Hussain', role: 'Data Analyst', department: 'Analytics',
      email: 'zainab.h@intern.com', phone: '+92 306 7890123',
      joinDate: 'Jan 15, 2026', endDate: 'Apr 15, 2026',
      tasksCompleted: 20, tasksPending: 0, checkInPercentage: 99.0,
      avatar: 'ZH', status: 'Completed', supervisor: 'Data Head',
      skills: ['Python', 'Pandas', 'Tableau', 'SQL'],
      project: 'Analytics Platform',
    },
    {
      name: 'Omar Sheikh', role: 'iOS Developer', department: 'Engineering',
      email: 'omar.sheikh@intern.com', phone: '+92 307 8901234',
      joinDate: 'Apr 1, 2026', endDate: 'Oct 1, 2026',
      tasksCompleted: 5, tasksPending: 10, checkInPercentage: 78.0,
      avatar: 'OS', status: 'Inactive', supervisor: 'Sara Lead',
      skills: ['Swift', 'SwiftUI', 'Xcode'],
      project: 'iOS App',
    },
  ]);
  console.log('✅ 8 interns created');

  // ── Announcements ────────────────────────────────────────────────────────────
  await Announcement.insertMany([
    {
      title: 'Welcome to Q2 Internship Batch!',
      message: 'We are excited to welcome all new interns. Please report to HR on Monday 9AM for orientation.',
      audience: 'All Interns', status: 'published', views: 94,
      publishedBy: 'Muhammad Admin', attachments: ['orientation_guide.pdf'],
    },
    {
      title: 'Monthly Performance Review — May',
      message: 'All managers are required to submit intern performance evaluations by May 5th.',
      audience: 'Managers Only', status: 'published', views: 12,
      publishedBy: 'Muhammad Admin',
    },
    {
      title: 'Office Closed — Eid Holiday',
      message: 'The office will remain closed from April 30 to May 3. Work from home is allowed.',
      audience: 'All Interns', status: 'published', views: 128,
      publishedBy: 'Muhammad Admin',
    },
    {
      title: 'New Project Kick-off: Mobile App v2',
      message: 'The Mobile App v2 project starts next week. Please check your assignment emails.',
      audience: 'Specific Interns', status: 'published', views: 31,
      publishedBy: 'Muhammad Admin', attachments: ['project_brief.pdf', 'timeline.xlsx'],
    },
    {
      title: 'Flutter Workshop — Internal Training',
      message: 'A Flutter workshop will be held on May 10. Registration mandatory for dev interns.',
      audience: 'Custom Group', status: 'draft', views: 0,
      publishedBy: 'Muhammad Admin',
    },
  ]);
  console.log('✅ 5 announcements created');

  console.log('\n🎉 Seed complete! You can now start the server with: npm run dev');
  process.exit(0);
}

seed().catch((err) => {
  console.error('Seed failed:', err);
  process.exit(1);
});
