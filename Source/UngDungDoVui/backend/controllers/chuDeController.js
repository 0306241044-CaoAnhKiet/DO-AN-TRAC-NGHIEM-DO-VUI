const chuDeService = require('../services/chuDeService');

// LẤY DANH SÁCH CHỦ ĐỀ
async function getAll(req, res) {
    try {
        const data = await chuDeService.getAll();

        res.status(200).json({
            success: true,
            message: 'Lấy danh sách chủ đề thành công!',
            data
        });
    } catch (error) {
        console.error('Lỗi lấy danh sách chủ đề:', error);
        res.status(error.statusCode || 500).json({
            success: false,
            message: error.message || 'Không thể lấy danh sách chủ đề!'
        });
    }
}

// LẤY CHI TIẾT CHỦ ĐỀ
async function getById(req, res) {
    try {
        const data = await chuDeService.getById(req.params.id);

        res.status(200).json({
            success: true,
            message: 'Lấy thông tin chủ đề thành công!',
            data
        });
    } catch (error) {
        res.status(error.statusCode || 500).json({
            success: false,
            message: error.message || 'Không thể lấy thông tin chủ đề!'
        });
    }
}

// THÊM CHỦ ĐỀ
async function create(req, res) {
    try {
        const data = await chuDeService.create(
            req.body.TenChuDe,
            req.body.MoTa,
            req.body.IconKey
        );

        res.status(201).json({
            success: true,
            message: 'Thêm chủ đề thành công!',
            data
        });
    } catch (error) {
        res.status(error.statusCode || 500).json({
            success: false,
            message: error.message || 'Không thể thêm chủ đề!'
        });
    }
}

// CẬP NHẬT CHỦ ĐỀ
async function update(req, res) {
    try {
        const data = await chuDeService.update(
            req.params.id,
            req.body.TenChuDe,
            req.body.MoTa,
            req.body.IconKey
        );

        res.status(200).json({
            success: true,
            message: 'Cập nhật chủ đề thành công!',
            data
        });
    } catch (error) {
        res.status(error.statusCode || 500).json({
            success: false,
            message: error.message || 'Không thể cập nhật chủ đề!'
        });
    }
}

// XÓA CHỦ ĐỀ
async function remove(req, res) {
    try {
        await chuDeService.remove(req.params.id);

        res.status(200).json({
            success: true,
            message: 'Xóa chủ đề thành công!'
        });
    } catch (error) {
        res.status(error.statusCode || 500).json({
            success: false,
            message: error.message || 'Không thể xóa chủ đề!'
        });
    }
}

module.exports = {
    getAll,
    getById,
    create,
    update,
    remove
};
