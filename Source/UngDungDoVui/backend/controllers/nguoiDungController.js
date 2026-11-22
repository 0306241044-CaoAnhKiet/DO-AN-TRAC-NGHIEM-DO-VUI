
const nguoiDungService = require('../services/nguoiDungService');

const getDanhSach = async (req, res) => {
    try {
        const { page, limit, search, status } = req.query;

        const trangThai = ['all', 'active', 'locked'].includes(status)
            ? status
            : 'all';

        const data = await nguoiDungService.getDanhSach({
            page,
            limit,
            search,
            status: trangThai
        });

        return res.status(200).json({
            success: true,
            data
        });
    } catch (error) {
        console.error('Lỗi lấy danh sách người dùng:', error);

        return res.status(500).json({
            success: false,
            message: 'Không thể tải danh sách tài khoản.'
        });
    }
};

const getThongKe = async (req, res) => {
    try {
        const data = await nguoiDungService.getThongKe();

        return res.status(200).json({
            success: true,
            data
        });
    } catch (error) {
        console.error('Lỗi thống kê tài khoản:', error);

        return res.status(500).json({
            success: false,
            message: 'Không thể lấy thống kê tài khoản.'
        });
    }
};

const khoaTaiKhoan = async (req, res) => {
    try {
        const maNguoiDung = Number(req.params.id);
        const { soNgay } = req.body;

        if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
            return res.status(400).json({
                success: false,
                message: 'Mã người dùng không hợp lệ.'
            });
        }

        // Chỉ chấp nhận 7 ngày, 30 ngày hoặc null (vĩnh viễn).
        if (soNgay !== 7 && soNgay !== 30 && soNgay !== null) {
            return res.status(400).json({
                success: false,
                message: 'Thời hạn khóa không hợp lệ.'
            });
        }

        const success = await nguoiDungService.khoaTaiKhoan(
            maNguoiDung,
            soNgay
        );

        if (!success) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy tài khoản.'
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Khóa tài khoản thành công.'
        });
    } catch (error) {
        console.error('Lỗi khóa tài khoản:', error);

        return res.status(500).json({
            success: false,
            message: 'Không thể khóa tài khoản.'
        });
    }
};

const moKhoaTaiKhoan = async (req, res) => {
    try {
        const maNguoiDung = Number(req.params.id);

        if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
            return res.status(400).json({
                success: false,
                message: 'Mã người dùng không hợp lệ.'
            });
        }

        const success = await nguoiDungService.moKhoaTaiKhoan(maNguoiDung);

        if (!success) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy tài khoản.'
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Mở khóa tài khoản thành công.'
        });
    } catch (error) {
        console.error('Lỗi mở khóa tài khoản:', error);

        return res.status(500).json({
            success: false,
            message: 'Không thể mở khóa tài khoản.'
        });
    }
};

const xoaTaiKhoan = async (req, res) => {
    try {
        const maNguoiDung = Number(req.params.id);

        if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
            return res.status(400).json({
                success: false,
                message: 'Mã người dùng không hợp lệ.'
            });
        }

        const success = await nguoiDungService.xoaMemTaiKhoan(maNguoiDung);

        if (!success) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy tài khoản.'
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Xóa tài khoản thành công.'
        });
    } catch (error) {
        console.error('Lỗi xóa tài khoản:', error);

        return res.status(500).json({
            success: false,
            message: 'Không thể xóa tài khoản.'
        });
    }
};

module.exports = {
    getDanhSach,
    getThongKe,
    khoaTaiKhoan,
    moKhoaTaiKhoan,
    xoaTaiKhoan
};
