const mongoose = require('mongoose');

const announcementSchema = new mongoose.Schema(
  {
    title:       { type: String, required: true, trim: true },
    message:     { type: String, required: true },
    audience:    {
      type: String,
      enum: ['All Interns', 'Managers Only', 'Specific Interns', 'Custom Group'],
      default: 'All Interns',
    },
    publishedBy: { type: String, default: 'Muhammad Admin' },
    status:      { type: String, enum: ['published', 'draft', 'scheduled'], default: 'draft' },
    views:       { type: Number, default: 0 },
    attachments: [{ type: String }],
    scheduledAt: { type: Date, default: null },
  },
  { timestamps: true }
);

// Virtual: formatted publishedAt for Flutter
announcementSchema.virtual('publishedAt').get(function () {
  if (this.status !== 'published') return '';
  return this.createdAt.toLocaleString('en-US', {
    month: 'short', day: 'numeric', year: 'numeric',
    hour: '2-digit', minute: '2-digit',
  });
});

announcementSchema.set('toJSON', { virtuals: true });

module.exports = mongoose.model('Announcement', announcementSchema);
