const router = require('express').Router();
const Message = require('../models/Message');
const auth = require('../middleware/auth');

// Get Chat History with specific user
router.get('/:userId', auth, async (req, res) => {
    try {
        const messages = await Message.find({
            $or: [
                { sender: req.user.id, receiver: req.params.userId },
                { sender: req.params.userId, receiver: req.user.id }
            ]
        }).sort({ createdAt: 1 });
        res.json(messages);
    } catch (err) { res.status(500).json(err); }
});

module.exports = router;
