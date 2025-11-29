const router = require('express').Router();
const multer = require('multer');
const { storage } = require('../config/cloudinary');
const upload = multer({ storage });
const Story = require('../models/Story');
const User = require('../models/User');
const auth = require('../middleware/auth');

// Get Stories (Following Only)
router.get('/', auth, async (req, res) => {
    try {
        const currentUser = await User.findById(req.user.id);
        const followingIds = currentUser.following;
        
        // Include own stories + stories from following
        const stories = await Story.find({ 
            user: { $in: [...followingIds, req.user.id] } 
        })
        .populate('user', 'username profilePic')
        .sort({ createdAt: -1 });
        
        res.json(stories);
    } catch (err) { res.status(500).json(err); }
});

// Upload Story
router.post('/', auth, upload.single('file'), async (req, res) => {
    try {
        const newStory = new Story({
            user: req.user.id,
            mediaUrl: req.file.path,
            mediaType: req.body.type || 'image'
        });
        await newStory.save();
        res.status(201).json(newStory);
    } catch (err) { res.status(500).json(err); }
});

module.exports = router;