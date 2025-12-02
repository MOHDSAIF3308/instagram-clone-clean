const router = require('express').Router();
const multer = require('multer');
const { storage } = require('../config/cloudinary');
const upload = multer({ storage });
const Post = require('../models/Post');
const auth = require('../middleware/auth');

// 1. Create Post
router.post('/', auth, upload.single('file'), async (req, res) => {
    try {
        const newPost = new Post({
            user: req.user.id,
            mediaUrl: req.file.path,
            mediaType: req.body.type, // 'image' or 'video'
            caption: req.body.caption
        });
        await newPost.save();
        res.status(201).json(newPost);
    } catch (err) { res.status(500).json(err); }
});

// 2. Get Feed (Dynamic: Handles Images OR Videos)
// Usage: GET /api/posts?type=video (for Reels) or GET /api/posts (defaults to image)
router.get('/', async (req, res) => {
    try {
        const type = req.query.type || 'image'; // Default to image if not specified
        
        const posts = await Post.find({ mediaType: type })
            .populate('user', 'username profilePic')
            .populate('comments.user', 'username profilePic')
            .sort({ createdAt: -1 });
            
        res.json(posts);
    } catch (err) { res.status(500).json(err); }
});

// 3. Like Post
router.put('/:id/like', auth, async (req, res) => {
    try {
        const post = await Post.findById(req.params.id);
        if (!post.likes.includes(req.user.id)) {
            await post.updateOne({ $push: { likes: req.user.id } });
        } else {
            await post.updateOne({ $pull: { likes: req.user.id } });
        }
        res.json("Success");
    } catch (err) { res.status(500).json(err); }
});

// 4. Add Comment
router.post('/:id/comment', auth, async (req, res) => {
    try {
        const post = await Post.findById(req.params.id);
        const comment = {
            user: req.user.id,
            text: req.body.text,
            createdAt: new Date()
        };
        await post.updateOne({ $push: { comments: comment } });
        res.status(200).json(comment);
    } catch (err) { res.status(500).json(err); }
});

module.exports = router;
