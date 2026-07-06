const express = require('express');
const Intern = require('../models/Intern');
const Announcement = require('../models/Announcement');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

// GET /api/dashboard/stats
router.get('/stats', protect, async (req, res) => {
  try {
    const [interns, announcements] = await Promise.all([
      Intern.find(),
      Announcement.find({ status: 'published' }),
    ]);

    const totalInterns     = interns.length;
    const activeInterns    = interns.filter((i) => i.status === 'Active').length;
    const inactiveInterns  = interns.filter((i) => i.status === 'Inactive').length;
    const completedInterns = interns.filter((i) => i.status === 'Completed').length;
    const totalTasks       = interns.reduce((s, i) => s + i.tasksCompleted + i.tasksPending, 0);
    const tasksDone        = interns.reduce((s, i) => s + i.tasksCompleted, 0);
    const tasksPending     = interns.reduce((s, i) => s + i.tasksPending, 0);

    // Recent activities (last 6 interns sorted by update)
    const recent = interns
      .sort((a, b) => new Date(b.updatedAt) - new Date(a.updatedAt))
      .slice(0, 6)
      .map((i) => ({
        name:   i.name,
        action: `Updated profile — ${i.role}`,
        time:   _timeAgo(i.updatedAt),
        avatar: i.avatar,
        type:   'task',
      }));

    res.json({
      totalInterns,
      activeInterns,
      inactiveInterns,
      completedInterns,
      totalTasks,
      tasksDone,
      tasksPending,
      totalAnnouncements: announcements.length,
      recentActivities: recent,
    });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

function _timeAgo(date) {
  const diff = Date.now() - new Date(date).getTime();
  const mins  = Math.floor(diff / 60000);
  const hours = Math.floor(diff / 3600000);
  const days  = Math.floor(diff / 86400000);
  if (mins  < 1)  return 'just now';
  if (mins  < 60) return `${mins} min ago`;
  if (hours < 24) return `${hours} hr ago`;
  return `${days} day${days > 1 ? 's' : ''} ago`;
}

module.exports = router;
