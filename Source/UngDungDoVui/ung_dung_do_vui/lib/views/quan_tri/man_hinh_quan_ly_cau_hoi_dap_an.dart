import 'package:flutter/material.dart';

class ManHinhQuanLyCauHoiDapAn extends StatelessWidget {
  const ManHinhQuanLyCauHoiDapAn({super.key});

  // Popup Thêm Câu Hỏi Mới
  void _hienThiPopupThemCauHoi(BuildContext context) {
    int selectedLevel = 0;
    int correctAns = 0; 
    final TextEditingController questionCtrl = TextEditingController();
    final List<TextEditingController> optionCtrls = List.generate(4, (_) => TextEditingController());
    const letters = ['A', 'B', 'C', 'D'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(color: Color(0xFFD6E4FF), shape: BoxShape.circle),
                          child: const Icon(Icons.add_circle, color: Color(0xFF0A49B5), size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Text('Thêm Câu Hỏi Mới', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text('Cấp độ nhận thức', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          _buildLevelTab('Dễ', const Color(0xFF15803D), 0, selectedLevel, (val) => setStateDialog(() => selectedLevel = val)),
                          _buildLevelTab('Vừa', const Color(0xFF3B82F6), 1, selectedLevel, (val) => setStateDialog(() => selectedLevel = val)),
                          _buildLevelTab('Khó', const Color(0xFFDC2626), 2, selectedLevel, (val) => setStateDialog(() => selectedLevel = val)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    RichText(
                      text: const TextSpan(
                        text: 'Nội dung câu hỏi ',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        children: [TextSpan(text: '*', style: TextStyle(color: Color(0xFFDC2626)))],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          TextField(
                            controller: questionCtrl,
                            maxLines: 3,
                            maxLength: 200,
                            onChanged: (_) => setStateDialog(() {}),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              counterText: '',
                              hintText: 'Nhập nội dung câu hỏi...',
                              hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                            ),
                          ),
                          Text('${questionCtrl.text.length}/200', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Các phương án đáp án', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                        Row(
                          children: [
                            Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF0A49B5)),
                            SizedBox(width: 4),
                            Text('Chọn 1 đáp án đúng', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0A49B5))),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(4, (index) {
                      final isCorrect = correctAns == index;
                      return GestureDetector(
                        onTap: () => setStateDialog(() => correctAns = index),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isCorrect ? const Color(0xFFEBF2FF) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isCorrect ? const Color(0xFF93C5FD) : const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 13,
                                backgroundColor: isCorrect ? const Color(0xFF0A49B5) : const Color(0xFFE2E8F0),
                                child: Text(letters[index], style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isCorrect ? Colors.white : const Color(0xFF475569))),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: optionCtrls[index],
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: 'Nhập phương án...',
                                    hintStyle: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                                    isDense: true,
                                  ),
                                ),
                              ),
                              if (isCorrect)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: const Color(0xFF6EE7B7), borderRadius: BorderRadius.circular(12)),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.check, size: 12, color: Color(0xFF065F46)),
                                      SizedBox(width: 3),
                                      Text('Đúng', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF065F46))),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFFE9EEF6),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Hủy', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1D6CE0),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.playlist_add_check, size: 20, color: Colors.white),
                            label: const Text('Thêm câu hỏi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLevelTab(String label, Color dotColor, int index, int selectedIndex, Function(int) onTap) {
    final isSelected = index == selectedIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 7, height: 7, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: const Color(0xFF0F172A))),
            ],
          ),
        ),
      ),
    );
  }

  // Popup Chỉnh Sửa Câu Hỏi
  void _hienThiPopupSuaCauHoi(BuildContext context, {required String id, required String topic, required String level, required String question, required List<String> options, required int initialCorrectIndex}) {
    int selectedLevel = level == 'Dễ' ? 0 : (level == 'Trung bình' ? 1 : 2);
    int correctAns = initialCorrectIndex;
    final TextEditingController questionCtrl = TextEditingController(text: question);
    final List<TextEditingController> optionCtrls = List.generate(4, (i) => TextEditingController(text: i < options.length ? options[i] : ''));
    const letters = ['A', 'B', 'C', 'D'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(color: Color(0xFFD6E4FF), shape: BoxShape.circle),
                          child: const Icon(Icons.edit, color: Color(0xFF0A49B5), size: 20),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Chỉnh Sửa Câu Hỏi', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                            const SizedBox(height: 2),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(8)),
                              child: Text('${id.replaceAll('ID: ', '')} • $topic', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Chủ đề & Phân loại', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              children: [
                                const Icon(Icons.park_outlined, size: 18, color: Color(0xFF0A49B5)),
                                const SizedBox(width: 6),
                                Expanded(child: Text(topic, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                                const Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF475569)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 5,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              children: [
                                _buildEditLevelBtn('Dễ', 0, selectedLevel, (val) => setStateDialog(() => selectedLevel = val)),
                                _buildEditLevelBtn('TB', 1, selectedLevel, (val) => setStateDialog(() => selectedLevel = val)),
                                _buildEditLevelBtn('Khó', 2, selectedLevel, (val) => setStateDialog(() => selectedLevel = val)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Nội dung câu hỏi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                        Text('${questionCtrl.text.length}/300 ký tự', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                      child: TextField(
                        controller: questionCtrl,
                        maxLines: 3,
                        maxLength: 300,
                        onChanged: (_) => setStateDialog(() {}),
                        style: const TextStyle(fontSize: 13, height: 1.4),
                        decoration: const InputDecoration(border: InputBorder.none, counterText: ''),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Danh sách đáp án (Chọn 1 đáp án đúng)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                    const SizedBox(height: 10),
                    ...List.generate(4, (index) {
                      final isCorrect = correctAns == index;
                      return GestureDetector(
                        onTap: () => setStateDialog(() => correctAns = index),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: isCorrect ? const Color(0xFFD6E4FF).withOpacity(0.6) : const Color(0xFFF4F6FA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 13,
                                backgroundColor: isCorrect ? const Color(0xFF0A49B5) : const Color(0xFFE2E8F0),
                                child: Text(letters[index], style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isCorrect ? Colors.white : const Color(0xFF475569))),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextField(
                                      controller: optionCtrls[index],
                                      style: TextStyle(fontSize: 13, fontWeight: isCorrect ? FontWeight.w600 : FontWeight.normal),
                                      decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
                                    ),
                                    if (isCorrect) ...[
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(color: const Color(0xFF6EE7B7), borderRadius: BorderRadius.circular(10)),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.check_circle, size: 11, color: Color(0xFF065F46)),
                                            SizedBox(width: 4),
                                            Text('Đáp án đúng', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF065F46))),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                isCorrect ? Icons.check_circle : Icons.radio_button_unchecked,
                                color: isCorrect ? const Color(0xFF0A49B5) : const Color(0xFF94A3B8),
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFFF1F5F9),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Hủy bỏ', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1D6CE0),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.save_outlined, size: 18, color: Colors.white),
                            label: const Text('Lưu thay đổi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEditLevelBtn(String text, int index, int selectedIndex, Function(int) onTap) {
    final isSelected = index == selectedIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? const Color(0xFF0A49B5) : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }

  // Popup Xóa Câu Hỏi
  void _hienThiPopupXoaCauHoi(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(color: Color(0xFFFEE2E2), shape: BoxShape.circle),
                  child: const Icon(Icons.delete_forever_outlined, color: Color(0xFFDC2626), size: 30),
                ),
                const SizedBox(height: 16),
                const Text('Xóa câu hỏi này?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                const SizedBox(height: 8),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(fontSize: 14, color: Color(0xFF475569), height: 1.5),
                    children: [
                      const TextSpan(text: 'Xóa câu hỏi mã\n'),
                      TextSpan(text: id.replaceAll('ID: ', ''), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      const TextSpan(text: ' khỏi ngân hàng đề?'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFE9EEF6),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Hủy', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.white),
                        label: const Text('Xác nhận xóa', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Kho đề thi
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFE9EEF6), borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF15803D), shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          const Text('Kho đề thi hoạt động', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text('1,480 câu hỏi khả dụng', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      const Text('Sẵn sàng phân bổ cho các phòng thi', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _hienThiPopupThemCauHoi(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A49B5), foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Tạo mới', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // Tiêu đề & Ô Tìm kiếm chủ đề
          const Text('CHỦ ĐỀ ĐỀ THI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
          const SizedBox(height: 8),
          TextField(
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo chủ đề.',
              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B)),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF0A49B5)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          
          // Lọc theo cấp độ
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildLevelChip('• Tất cả cấp độ', bg: const Color(0xFFE9EEF6), fg: const Color(0xFF334155)), const SizedBox(width: 8),
                _buildLevelChip('• Dễ', bg: const Color(0xFF15803D), fg: Colors.white), const SizedBox(width: 8),
                _buildLevelChip('Trung bình', bg: const Color(0xFFE9EEF6), fg: const Color(0xFF334155)), const SizedBox(width: 8),
                _buildLevelChip('Khó', bg: const Color(0xFFE9EEF6), fg: const Color(0xFF334155)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Danh sách Câu hỏi
          _buildQuestionCard(
            context: context,
            topic: 'Thiên nhiên', level: 'Dễ', levelBg: const Color(0xFF15803D), levelFg: Colors.white, id: 'ID: #Q-8041',
            question: 'Rừng mưa nhiệt đới Amazon đóng vai trò cung cấp khoảng bao nhiêu phần trăm lượng oxy của toàn Trái Đất?',
            options: ['Khoảng 5% - 8%', 'Khoảng 20% (Lá phổi xanh hành tinh)', 'Khoảng 50%', 'Khoảng 75%'], correctIndex: 1,
          ),
          const SizedBox(height: 14),
          _buildQuestionCard(
            context: context,
            topic: 'Thiên nhiên', level: 'Trung bình', levelBg: const Color(0xFF3B82F6), levelFg: Colors.white, id: 'ID: #Q-8042',
            question: "Hiện tượng 'Cực quang' (Aurora Borealis) thường xuất hiện chủ yếu ở khu vực bán cầu nào?",
            options: ['Bắc Bán Cầu (Bắc cực)', 'Vùng xích đạo', 'Nam Bán Cầu (chỉ xảy ra Aurora Australis)'], correctIndex: 0,
          ),
          const SizedBox(height: 14),
          _buildQuestionCard(
            context: context,
            topic: 'Động vật', level: 'Khó', levelBg: const Color(0xFFFEE2E2), levelFg: const Color(0xFFB91C1C), id: 'ID: #Q-9104',
            question: 'Loài thú có vú duy nhất nào sở hữu khả năng bay thực thụ thay vì chỉ lượn trên không khí?',
            options: ['Sóc bay Colugo', 'Thú có túi bay Sugar Glider', 'Loài dơi (Bộ Chiroptera)'], correctIndex: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildLevelChip(String label, {required Color bg, required Color fg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
    );
  }

  Widget _buildQuestionCard({required BuildContext context, required String topic, required String level, required Color levelBg, required Color levelFg, required String id, required String question, required List<String> options, required int correctIndex}) {
    const letters = ['A', 'B', 'C', 'D'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFD6E4FF), borderRadius: BorderRadius.circular(12)), child: Text(topic, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0A49B5)))),
              const SizedBox(width: 6),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: levelBg, borderRadius: BorderRadius.circular(12)), child: Text(level, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: levelFg))),
              const SizedBox(width: 8),
              Text(id, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              const Spacer(),
              GestureDetector(
                onTap: () => _hienThiPopupSuaCauHoi(context, id: id, topic: topic, level: level, question: question, options: options, initialCorrectIndex: correctIndex),
                child: const CircleAvatar(radius: 15, backgroundColor: Color(0xFFE9EEF6), child: Icon(Icons.edit_outlined, size: 16, color: Color(0xFF334155))),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _hienThiPopupXoaCauHoi(context, id),
                child: const CircleAvatar(radius: 15, backgroundColor: Color(0xFFE9EEF6), child: Icon(Icons.delete_outline, size: 16, color: Color(0xFF334155))),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(question, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, height: 1.4)),
          const SizedBox(height: 12),
          ...List.generate(options.length, (index) {
            final isCorrect = index == correctIndex;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isCorrect ? const Color(0xFFD1FAE5) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: isCorrect ? Border.all(color: const Color(0xFF15803D), width: 1.5) : null,
              ),
              child: Row(
                children: [
                  CircleAvatar(radius: 12, backgroundColor: isCorrect ? const Color(0xFF15803D) : const Color(0xFFD6E4FF), child: Text(letters[index], style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isCorrect ? Colors.white : const Color(0xFF0A49B5)))),
                  const SizedBox(width: 10),
                  Expanded(child: Text(options[index], style: TextStyle(fontSize: 13, fontWeight: isCorrect ? FontWeight.bold : FontWeight.normal, color: isCorrect ? const Color(0xFF14532D) : const Color(0xFF334155)))),
                  if (isCorrect) const Icon(Icons.check_circle_outline, color: Color(0xFF15803D), size: 20),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}