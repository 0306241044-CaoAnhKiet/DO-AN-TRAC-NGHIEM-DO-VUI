
const caiDatService = require('../services/caiDatService');

// GET: Lấy cài đặt
async function getCaiDat(req, res) {
    try {
        const data = await caiDatService.layCaiDat();

        return res.status(200).json({
            success: true,
            message: 'Lấy cài đặt thành công.',
            data: data
        });
    } catch (error) {
        console.error('Lỗi lấy cài đặt:', error);

        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
}

// PUT: Cập nhật giao diện
async function updateGiaoDien(req, res) {
    try {
        const { GiaoDien } = req.body;

        if (!GiaoDien || !['Sáng', 'Tối'].includes(GiaoDien)) {
            return res.status(400).json({
                success: false,
                message: 'Giao diện chỉ được phép là Sáng hoặc Tối.'
            });
        }

        const data = await caiDatService.capNhatGiaoDien(GiaoDien);

        return res.status(200).json({
            success: true,
            message: 'Cập nhật giao diện thành công.',
            data: data
        });
    } catch (error) {
        console.error('Lỗi cập nhật giao diện:', error);

        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
}

module.exports = {
    getCaiDat,
    updateGiaoDien
};
