require('dotenv').config();
const express = require('express');
const http = require('http');
const socketIo = require('socket.io');
const cors = require('cors');
const connectDB = require('./database/db');
const app = express();
const userRoutes = require('./routes/UserRoutes');
const requestRoutes = require('./routes/RequestRoutes');
const receiverRoutes = require('./routes/ReceiverRoutes');
const itemRoutes = require('./routes/ItemRoutes');

app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(cors());

const server = http.createServer(app);
const io = socketIo(server, {
    cors: {
        origin: "http://localhost:5000",
        methods: ["GET", "POST", "PUT", "DELETE"]
    }
});

app.set('io', io);

io.on('connection', (socket) => {
    console.log('User connected:', socket.id);

    socket.on('join-room', (userId) => {
        socket.join(`user_${userId}`);
        console.log(`User ${userId} joined their room`);
    });

    socket.on('join-admin', () => {
        socket.join('admin');
        console.log('Admin joined admin room');
    });

    socket.on('disconnect', () => {
        console.log('User disconnected:', socket.id);
    });
});

app.use('/api/users', userRoutes);
app.use('/api/requests', requestRoutes);
app.use('/api/receiver', receiverRoutes);
app.use('/api/items', itemRoutes);

connectDB().then(() => {
    const PORT = process.env.PORT || 3000;
    server.listen(PORT, () => {
        console.log(`Server is running on port ${PORT}`);
    });
}).catch((err) => {
    console.error('Failed to connect to the database:', err);
    process.exit(1);
});
