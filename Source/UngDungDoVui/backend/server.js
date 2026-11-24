
require('dotenv').config();

const http = require('http');
const { Server } = require('socket.io');

const app = require('./app');
const { connectDB } = require('./config/database');

const PORT = process.env.PORT || 3000;

// Tạo HTTP Server
const server = http.createServer(app);

// Khởi tạo Socket.IO
const io = new Server(server, {
    cors: {
        origin: '*',
        methods: ['GET', 'POST']
    }
});

// Cho phép Controller sử dụng Socket.IO
app.set('io', io);

// Xử lý kết nối Socket.IO
io.on('connection', (socket) => {
    console.log('Người dùng kết nối Socket.IO:', socket.id);

    socket.on('disconnect', () => {
        console.log('Người dùng ngắt kết nối:', socket.id);
    });
});

// Khởi động Server
const startServer = async () => {
    try {
        await connectDB();

        server.listen(PORT, '0.0.0.0', () => { //server.listen(PORT, '0.0.0.0', () => { để điện thoại có thể truy cập Backend qua Wi-Fi LAN.
            console.log(`Server đang chạy tại http://localhost:${PORT}`);
            console.log('Socket.IO đã sẵn sàng!');
        });

    } catch (error) {
        console.error('Không thể khởi động Server:', error.message);
        process.exit(1);
    }
};

startServer();
