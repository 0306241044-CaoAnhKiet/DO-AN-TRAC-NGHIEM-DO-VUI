
require('dotenv').config();

const http = require('http');
const { Server } = require('socket.io');

const app = require('./app');
const { connectDB, sql } = require('./config/database');

const chatRoutes = require('./routes/chat');

app.use('/api/chat', chatRoutes);

const PORT = process.env.PORT || 3000;

const server = http.createServer(app);

const io = new Server(server, {
    cors: {
        origin: '*',
        methods: ['GET', 'POST']
    }
});

app.set('io', io);

io.on('connection', (socket) => {
    console.log('Người dùng kết nối Socket.IO:', socket.id);

    // User hoặc Admin tham gia phòng chat
    socket.on('tham_gia_chat', async (data) => {
        try {
            const maNguoiDung = parseInt(data?.maNguoiDung);

            if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
                return;
            }

            const pool = await connectDB();

            const result = await pool.request()
                .input('MaNguoiDung', sql.Int, maNguoiDung)
                .query(`
                    SELECT MaNguoiDung, QuyenTruyCap
                    FROM NguoiDung
                    WHERE MaNguoiDung = @MaNguoiDung
                `);

            if (result.recordset.length === 0) {
                console.log('Không tìm thấy người dùng:', maNguoiDung);
                return;
            }

            const quyen = result.recordset[0].QuyenTruyCap;

            if (quyen === 'Admin') {
                socket.join('admins');
                console.log(`Admin ${maNguoiDung} tham gia phòng admins`);
            } else if (quyen === 'User') {
                socket.join(`user_${maNguoiDung}`);
                console.log(`User ${maNguoiDung} tham gia phòng user_${maNguoiDung}`);
            }

        } catch (error) {
            console.error('Lỗi tham gia phòng chat:', error);
        }
    });

    socket.on('disconnect', () => {
        console.log('Người dùng ngắt kết nối:', socket.id);
    });
});

const startServer = async () => {
    try {
        await connectDB();

        server.listen(PORT, '0.0.0.0', () => {
            console.log(`Server đang chạy tại http://localhost:${PORT}`);
            console.log('Socket.IO đã sẵn sàng!');
        });

    } catch (error) {
        console.error('Không thể khởi động Server:', error.message);
        process.exit(1);
    }
};

startServer();
