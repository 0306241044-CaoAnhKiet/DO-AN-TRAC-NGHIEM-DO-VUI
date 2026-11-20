const chuDeModel = require('../models/chuDeModel');

function taoLoi(message, statusCode) {
    const error = new Error(message);
    error.statusCode = statusCode;
    return error;
}

function kiemTraMaChuDe(maChuDe) {
    const id = Number(maChuDe);

    if (!Number.isInteger(id) || id <= 0) {
        throw taoLoi('Mã chủ đề không hợp lệ!', 400);
    }

    return id;
}

function kiemTraTenChuDe(tenChuDe) {
    if (typeof tenChuDe !== 'string' || !tenChuDe.trim()) {
        throw taoLoi('Tên chủ đề không được để trống!', 400);
    }

    const ten = tenChuDe.trim();

    if (ten.length > 100) {
        throw taoLoi('Tên chủ đề không được vượt quá 100 ký tự!', 400);
    }

    return ten;
}

function kiemTraMoTa(moTa) {
    if (moTa === undefined || moTa === null) return null;

    if (typeof moTa !== 'string') {
        throw taoLoi('Mô tả chủ đề phải là chuỗi ký tự!', 400);
    }

    const moTaDaTrim = moTa.trim();

    if (moTaDaTrim.length > 500) {
        throw taoLoi('Mô tả không được vượt quá 500 ký tự!', 400);
    }

    return moTaDaTrim || null;
}

function kiemTraIconKey(iconKey) {
    if (iconKey === undefined || iconKey === null || iconKey === '') {
        return 'park_outlined';
    }

    if (typeof iconKey !== 'string') {
        throw taoLoi('Biểu tượng chủ đề không hợp lệ!', 400);
    }

    const key = iconKey.trim();

    if (!key || key.length > 50) {
        throw taoLoi('Mã biểu tượng phải có từ 1 đến 50 ký tự!', 400);
    }

    return key;
}

// LẤY DANH SÁCH
async function getAll() {
    return await chuDeModel.getAll();
}

// LẤY CHI TIẾT
async function getById(maChuDe) {
    const id = kiemTraMaChuDe(maChuDe);
    const chuDe = await chuDeModel.getById(id);

    if (!chuDe) {
        throw taoLoi('Không tìm thấy chủ đề!', 404);
    }

    return chuDe;
}

// THÊM
async function create(tenChuDe, moTa, iconKey) {
    const ten = kiemTraTenChuDe(tenChuDe);
    const moTaHopLe = kiemTraMoTa(moTa);
    const iconHopLe = kiemTraIconKey(iconKey);

    return await chuDeModel.create(ten, moTaHopLe, iconHopLe);
}

// SỬA
async function update(maChuDe, tenChuDe, moTa, iconKey) {
    const id = kiemTraMaChuDe(maChuDe);
    const ten = kiemTraTenChuDe(tenChuDe);
    const moTaHopLe = kiemTraMoTa(moTa);
    const iconHopLe = kiemTraIconKey(iconKey);

    const chuDeCu = await chuDeModel.getById(id);

    if (!chuDeCu) {
        throw taoLoi('Không tìm thấy chủ đề!', 404);
    }

    return await chuDeModel.update(id, ten, moTaHopLe, iconHopLe);
}

// XÓA
async function remove(maChuDe) {
    const id = kiemTraMaChuDe(maChuDe);
    const chuDe = await chuDeModel.getById(id);

    if (!chuDe) {
        throw taoLoi('Không tìm thấy chủ đề!', 404);
    }

    const coDuLieu = await chuDeModel.hasRelatedData(id);

    if (coDuLieu) {
        throw taoLoi(
            'Không thể xóa chủ đề vì đã có câu hỏi, bài làm hoặc dữ liệu xếp hạng liên quan!',
            409
        );
    }

    try {
        await chuDeModel.remove(id);
    } catch (error) {
        // SQL Server error 547: bị ràng buộc khóa ngoại khi xóa.
        const maLoiSql = error.number || error.originalError?.info?.number;
        if (maLoiSql === 547) {
            throw taoLoi(
                'Không thể xóa chủ đề vì vẫn còn dữ liệu ở bảng khác tham chiếu đến chủ đề này!',
                409
            );
        }
        throw error;
    }

    return true;
}

module.exports = {
    getAll,
    getById,
    create,
    update,
    remove
};
