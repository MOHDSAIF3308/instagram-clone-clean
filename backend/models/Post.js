const mongoose = require('mongoose');
const PostSchema = new mongoose.Schema({
    user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    mediaUrl: { type: String, required: true },
    mediaType: { type: String, enum: ['image', 'video'], default: 'image' },
    caption: String,
    likes: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],
    comments: [{ user: { type: mongoose.Schema.Types.ObjectId, ref: 'User' }, text: String }]
}, { timestamps: true });
module.exports = mongoose.model('Post', PostSchema);