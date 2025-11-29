const router = require('express').Router();
const User = require('../models/User');
const auth = require('../middleware/auth');

// Search Users
router.get('/search', async (req, res) => {
    const query = req.query.username;
    try {
        // Return followers so frontend knows if we already follow them
        const users = await User.find({
            username: { $regex: query, $options: "i" }
        }).select("username profilePic _id followers");
        res.json(users);
    } catch (err) { res.status(500).json(err); }
});

// Follow / Unfollow
router.put('/:id/follow', auth, async (req, res) => {
    if (req.user.id !== req.params.id) {
        try {
            const userToFollow = await User.findById(req.params.id);
            const currentUser = await User.findById(req.user.id);
            
            if (!userToFollow.followers.includes(req.user.id)) {
                await userToFollow.updateOne({ $push: { followers: req.user.id } });
                await currentUser.updateOne({ $push: { following: req.params.id } });
                res.status(200).json("Followed");
            } else {
                await userToFollow.updateOne({ $pull: { followers: req.user.id } });
                await currentUser.updateOne({ $pull: { following: req.params.id } });
                res.status(200).json("Unfollowed");
            }
        } catch (err) { res.status(500).json(err); }
    } else {
        res.status(403).json("You cannot follow yourself");
    }
});

// Get Users I Follow (For Chat List)
router.get('/following', auth, async (req, res) => {
    try {
        const user = await User.findById(req.user.id);
        const following = await Promise.all(
            user.following.map(id => User.findById(id).select("username profilePic _id"))
        );
        res.json(following);
    } catch (err) { res.status(500).json(err); }
});

module.exports = router;