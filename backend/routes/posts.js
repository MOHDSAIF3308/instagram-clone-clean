const router = require('express').Router();
const multer = require('multer');
const { storage } = require('../config/cloudinary');
const upload = multer({ storage });
const Post = require('../models/Post');
const auth = require('../middleware/auth');

// ... (Keep Create, Get Feed, Like routes from V10) ...

// Create Post
router.post('/', auth, upload.single('file'), async (req, res) => {
    try {
        const newPost = new Post({
            user: req.user.id,
            mediaUrl: req.file.path,
            mediaType: req.body.type,
            caption: req.body.caption
        });
        await newPost.save();
        res.status(201).json(newPost);
    } catch (err) { res.status(500).json(err); }
});

// Get Feed
router.get('/', async (req, res) => {
    try {
        const posts = await Post.find({ mediaType: 'image' })
            .populate('user', 'username profilePic')
            .populate('comments.user', 'username profilePic') // Populate comments
            .sort({ createdAt: -1 });
        res.json(posts);
    } catch (err) { res.status(500).json(err); }
});

// Like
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

// NEW: Add Comment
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
