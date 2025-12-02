const router = require('express').Router();
const Message = require('../models/Message');
const User = require('../models/User'); // Import User model
const auth = require('../middleware/auth');

// 1. Get Inbox / Conversations (Users I have chatted with)
// MUST BE BEFORE /:userId route
router.get('/conversations', auth, async (req, res) => {
    try {
        const currentUserId = req.user.id;

        // Find all messages where I am sender OR receiver
        const messages = await Message.find({
            $or: [{ sender: currentUserId }, { receiver: currentUserId }]
        }).sort({ createdAt: -1 });

        // Extract unique IDs of the people I talked to
        const contactIds = new Set();
        messages.forEach(msg => {
            const otherId = msg.sender.toString() === currentUserId
                ? msg.receiver.toString()
                : msg.sender.toString();
            contactIds.add(otherId);
        });

        // Get details for those users
        const contacts = await User.find({ _id: { $in: Array.from(contactIds) } })
            .select('username profilePic _id');

        res.json(contacts);
    } catch (err) {
        res.status(500).json(err);
    }
});

// 2. Get Chat History with specific user
router.get('/:userId', auth, async (req, res) => {
    try {
        const messages = await Message.find({
            $or: [
                { sender: req.user.id, receiver: req.params.userId },
                { sender: req.params.userId, receiver: req.user.id }
            ]
        }).sort({ createdAt: 1 });

        res.json(messages);
    } catch (err) {
        res.status(500).json(err);
    }
});

module.exports = router;