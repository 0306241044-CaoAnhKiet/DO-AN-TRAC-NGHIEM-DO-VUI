
const ChuDeModel = require('../models/chuDeModel');
const chuDeService = require('../services/chuDeService');

class ChuDeController {

    // LẤY DANH SÁCH CHỦ ĐỀ (GIỮ CHỨC NĂNG CŨ)
    static async layDanhSachChuDe(req, res) {
        try {
            const danhSach = await ChuDeModel.layDanhSachChuDe();

            return res.status(200).json({
                success: true,
                data: danhSach
            });
        } catch (error) {
            console.error('Lỗi lấy danh sách chủ đề:', error);

            return res.status(500).json({
                success: false,
                message: 'Không thể lấy danh sách chủ đề!'
            });
        }
    }

    // LẤY TẤT CẢ CHỦ ĐỀ
    static async getAll(req, res) {
        try {
            const data = await chuDeService.getAll();

            return res.status(200).json({
                success: true,
                message: 'Lấy danh sách chủ đề thành công!',
                data
            });
        } catch (error) {
            console.error('Lỗi lấy danh sách chủ đề:', error);

            return res.status(error.statusCode || 500).json({
                success: false,
                message: error.message || 'Không thể lấy danh sách chủ đề!'
            });
        }
    }

    // LẤY CHI TIẾT CHỦ ĐỀ
    static async getById(req, res) {
        try {
            const data = await chuDeService.getById(req.params.id);

            return res.status(200).json({
                success: true,
                message: 'Lấy thông tin chủ đề thành công!',
                data
            });
        } catch (error) {
            return res.status(error.statusCode || 500).json({
                success: false,
                message: error.message || 'Không thể lấy thông tin chủ đề!'
            });
        }
    }

    // THÊM CHỦ ĐỀ
    static async create(req, res) {
        try {
            const data = await chuDeService.create(
                req.body.TenChuDe,
                req.body.MoTa,
                req.body.IconKey
            );

            return res.status(201).json({
                success: true,
                message: 'Thêm chủ đề thành công!',
                data
            });
        } catch (error) {
            return res.status(error.statusCode || 500).json({
                success: false,
                message: error.message || 'Không thể thêm chủ đề!'
            });
        }
    }

    // CẬP NHẬT CHỦ ĐỀ
    static async update(req, res) {
        try {
            const data = await chuDeService.update(
                req.params.id,
                req.body.TenChuDe,
                req.body.MoTa,
                req.body.IconKey
            );

            return res.status(200).json({
                success: true,
                message: 'Cập nhật chủ đề thành công!',
                data
            });
        } catch (error) {
            return res.status(error.statusCode || 500).json({
                success: false,
                message: error.message || 'Không thể cập nhật chủ đề!'
            });
        }
    }

    // XÓA CHỦ ĐỀ
    static async remove(req, res) {
        try {
            await chuDeService.remove(req.params.id);

            return res.status(200).json({
                success: true,
                message: 'Đã ẩn chủ đề. Dữ liệu làm bài và lịch sử cũ vẫn được giữ nguyên.'
            });
        } catch (error) {
            return res.status(error.statusCode || 500).json({
                success: false,
                message: error.message || 'Không thể xóa chủ đề!'
            });
        }
    }
}

module.exports = ChuDeController;
