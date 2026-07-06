const express = require('express');
const Announcement = require('../models/Announcement');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

// GET /api/announcements?status=published
router.get('/', protect, async (req, res) => {
  try {
    const { status } = req.query;
    const filter = status ? { status } : {};
    const announcements = await Announcement.find(filter).sort({ createdAt: -1 });
    res.json(announcements);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// GET /api/announcements/:id
router.get('/:id', protect, async (req, res) => {
  try {
    const ann = await Announcement.findById(req.params.id);
    if (!ann) return res.status(404).json({ message: 'Announcement not found' });
    res.json(ann);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// POST /api/announcements
router.post('/', protect, async (req, res) => {
  try {
    const ann = await Announcement.create({
      ...req.body,
      publishedBy: req.user.name,
    });
    res.status(201).json(ann);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
});

// PUT /api/announcements/:id  (also handles incrementing views)
router.put('/:id', protect, async (req, res) => {
  try {
    const ann = await Announcement.findByIdAndUpdate(req.params.id, req.body, {
      new: true,
      runValidators: true,
    });
    if (!ann) return res.status(404).json({ message: 'Announcement not found' });
    res.json(ann);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
});

// PATCH /api/announcements/:id/view  (increment view count)
router.patch('/:id/view', protect, async (req, res) => {
  try {
    const ann = await Announcement.findByIdAndUpdate(
      req.params.id,
      { $inc: { views: 1 } },
      { new: true }
    );
    res.json(ann);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// DELETE /api/announcements/:id
router.delete('/:id', protect, async (req, res) => {
  try {
    const ann = await Announcement.findByIdAndDelete(req.params.id);
    if (!ann) return res.status(404).json({ message: 'Announcement not found' });
    res.json({ message: 'Announcement deleted' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

module.exports = router;
