const jwt = require('jsonwebtoken');

const generateToken = (nguoiDung) => {
    return jwt.sign(
        {
            id: nguoiDung.MaNguoiDung,
            tenTaiKhoan: nguoiDung.TenTaiKhoan,
            quyenTruyCap: nguoiDung.QuyenTruyCap
        },
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
    );
};

module.exports = generateToken;