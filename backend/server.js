const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const dotenv = require('dotenv');
const http = require('http');
const { Server } = require('socket.io');
const Message = require('./models/Message');
const User = require('./models/User'); // Import User model for lookup

dotenv.config();
const app = express();
const server = http.createServer(app);

app.use(cors());
app.use(express.json());

mongoose.connect(process.env.MONGO_URI)
  .then(() => console.log('✅ MongoDB Connected'))
  .catch(err => console.error(err));

// Routes
app.use('/api/auth', require('./routes/auth'));
app.use('/api/posts', require('./routes/posts'));
app.use('/api/stories', require('./routes/stories'));
app.use('/api/messages', require('./routes/messages'));
app.use('/api/users', require('./routes/users')); 
// Socket.io
const io = new Server(server, { cors: { origin: "*" } });

io.on('connection', (socket) => {
    socket.on('join_room', (userId) => socket.join(userId));

    socket.on('send_message', async (data) => {
        try {
            let receiverId = data.receiverId;

            // FIX: If receiverId is a username (not a valid ObjectId), find the user first
            if (!mongoose.Types.ObjectId.isValid(receiverId)) {
                const user = await User.findOne({ username: receiverId });
                if (user) {
                    receiverId = user._id; // Use the found ID
                } else {
                    console.error(`User ${data.receiverId} not found`);
                    return;
                }
            }

            // Save Message to DB
            const newMessage = new Message({
                sender: data.senderId,
                receiver: receiverId, // Use the resolved ID
                text: data.message
            });
            await newMessage.save();
            
            // Emit to receiver
            io.to(receiverId.toString()).emit('receive_message', data);
        } catch (err) {
            console.error("Message Save Error:", err);
        }
    });
});

const PORT = process.env.PORT || 5000;
server.listen(PORT, '0.0.0.0', () => console.log(`🚀 Server on ${PORT}`));