const express = require('express');
const Intern = require('../models/Intern');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

// GET /api/interns?status=Active&search=aisha
router.get('/', protect, async (req, res) => {
  try {
    const { status, search } = req.query;
    const filter = {};
    if (status && status !== 'All') filter.status = status;
    if (search) {
      filter.$or = [
        { name:       { $regex: search, $options: 'i' } },
        { role:       { $regex: search, $options: 'i' } },
        { department: { $regex: search, $options: 'i' } },
      ];
    }
    const interns = await Intern.find(filter).sort({ createdAt: -1 });
    res.json(interns);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// GET /api/interns/:id
router.get('/:id', protect, async (req, res) => {
  try {
    const intern = await Intern.findById(req.params.id);
    if (!intern) return res.status(404).json({ message: 'Intern not found' });
    res.json(intern);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// POST /api/interns
router.post('/', protect, async (req, res) => {
  try {
    const intern = await Intern.create(req.body);
    res.status(201).json(intern);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
});

// PUT /api/interns/:id
router.put('/:id', protect, async (req, res) => {
  try {
    const intern = await Intern.findByIdAndUpdate(req.params.id, req.body, {
      new: true,
      runValidators: true,
    });
    if (!intern) return res.status(404).json({ message: 'Intern not found' });
    res.json(intern);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
});

// DELETE /api/interns/:id
router.delete('/:id', protect, async (req, res) => {
  try {
    const intern = await Intern.findByIdAndDelete(req.params.id);
    if (!intern) return res.status(404).json({ message: 'Intern not found' });
    res.json({ message: 'Intern deleted' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

module.exports = router;
