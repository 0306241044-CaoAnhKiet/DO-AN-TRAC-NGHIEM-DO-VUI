const cauHoiService = require('../services/cauHoiService');

class CauHoiController {
async getAll(req, res) {
    try {
        const page = Number(req.query.page) || 1;
        const pageSize = Number(req.query.pageSize) || 20;
        const search = req.query.search || '';
        const maChuDe = req.query.maChuDe
            ? Number(req.query.maChuDe)
            : null;

        const data = await cauHoiService.getAll({
            page,
            pageSize,
            search,
            maChuDe
        });

        res.json({
            success: true,
            data: data.items,
            pagination: data.pagination
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
}
    async insert(req, res) {
        try {
            const { maChuDe, noiDungCauHoi, dapAn } = req.body;

            if (!maChuDe || !noiDungCauHoi?.trim()) {
                return res.status(400).json({
                    success: false,
                    message: 'Vui lòng nhập chủ đề và nội dung câu hỏi.'
                });
            }

            if (!Array.isArray(dapAn) || dapAn.length !== 4) {
                return res.status(400).json({
                    success: false,
                    message: 'Câu hỏi phải có đúng 4 đáp án.'
                });
            }

            if (dapAn.some(x => !x.noiDungDapAn?.trim())) {
                return res.status(400).json({
                    success: false,
                    message: 'Vui lòng nhập đủ 4 đáp án.'
                });
            }

            if (dapAn.filter(x => x.laDapAnDung === true).length !== 1) {
                return res.status(400).json({
                    success: false,
                    message: 'Phải chọn đúng 1 đáp án đúng.'
                });
            }

            const id = await cauHoiService.insert(req.body);

            res.status(201).json({
                success: true,
                message: 'Thêm câu hỏi thành công.',
                data: { maCauHoi: id }
            });
        } catch (error) {
            res.status(500).json({
                success: false,
                message: error.message
            });
        }
    }

    async update(req, res) {
        try {
            const id = Number(req.params.id);
            const { maChuDe, noiDungCauHoi, dapAn } = req.body;

            if (!Number.isInteger(id) || id <= 0) {
                return res.status(400).json({
                    success: false,
                    message: 'Mã câu hỏi không hợp lệ.'
                });
            }

            if (!maChuDe || !noiDungCauHoi?.trim()) {
                return res.status(400).json({
                    success: false,
                    message: 'Vui lòng nhập chủ đề và nội dung câu hỏi.'
                });
            }

            if (
                !Array.isArray(dapAn) ||
                dapAn.length !== 4 ||
                dapAn.some(x => !x.noiDungDapAn?.trim()) ||
                dapAn.filter(x => x.laDapAnDung === true).length !== 1
            ) {
                return res.status(400).json({
                    success: false,
                    message: 'Cần đủ 4 đáp án và chọn đúng 1 đáp án đúng.'
                });
            }

            await cauHoiService.update(id, req.body);

            res.json({
                success: true,
                message: 'Cập nhật câu hỏi thành công.'
            });
        } catch (error) {
            res.status(500).json({
                success: false,
                message: error.message
            });
        }
    }

    async delete(req, res) {
        try {
            const id = Number(req.params.id);

            if (!Number.isInteger(id) || id <= 0) {
                return res.status(400).json({
                    success: false,
                    message: 'Mã câu hỏi không hợp lệ.'
                });
            }

            await cauHoiService.delete(id);

            res.json({
                success: true,
                message: 'Xóa câu hỏi thành công.'
            });
        } catch (error) {
            res.status(500).json({
                success: false,
                message: error.message
            });
        }
    }
}

module.exports = new CauHoiController();