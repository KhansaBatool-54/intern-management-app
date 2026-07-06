const mongoose = require('mongoose');

const internSchema = new mongoose.Schema(
  {
    name:               { type: String, required: true, trim: true },
    role:               { type: String, required: true },
    department:         { type: String, required: true },
    email:              { type: String, required: true, unique: true, lowercase: true },
    phone:              { type: String, default: '' },
    joinDate:           { type: String, required: true },
    endDate:            { type: String, required: true },
    tasksCompleted:     { type: Number, default: 0 },
    tasksPending:       { type: Number, default: 0 },
    checkInPercentage:  { type: Number, default: 0, min: 0, max: 100 },
    avatar:             { type: String, default: '' },   // initials e.g. "AK"
    status:             { type: String, enum: ['Active', 'Inactive', 'Completed'], default: 'Active' },
    supervisor:         { type: String, default: '' },
    skills:             [{ type: String }],
    project:            { type: String, default: '' },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Intern', internSchema);
