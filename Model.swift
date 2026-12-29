import Foundation

enum Loai: String, Codable, CaseIterable, Identifiable {
    case thu = "Thu", xang = "Tiền xăng", sua = "Tiền sửa", baoDuong = "Bảo dưỡng", khac = "Khác"
    var id: Self { self }
    static let chi: [Loai] = [.xang, .sua, .baoDuong, .khac]
}

struct Khoan: Codable, Identifiable {
    var id = UUID()
    var loai: Loai
    var soTien: Int
    var ngay: Date
    var ghiChu: String
}

func tong(_ ds: [Khoan], _ loai: [Loai]) -> Int {
    ds.filter { loai.contains($0.loai) }.reduce(0) { $0 + $1.soTien }
}
