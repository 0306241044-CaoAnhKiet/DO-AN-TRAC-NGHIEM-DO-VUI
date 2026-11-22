require('dotenv').config();

const app = require('./app');

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`Server đang chạy tại http://localhost:${PORT}`);
});


const app = require('./app');
const { connectDB } = require('./config/database');

const PORT = process.env.PORT || 3000;

const startServer = async () => {
    try {
        await connectDB();

        app.listen(PORT, () => {
            console.log(`Server đang chạy tại http://localhost:${PORT}`);
        });

    } catch (error) {
        console.error('Không thể khởi động Server:', error.message);
        process.exit(1);
    }
};

startServer();

