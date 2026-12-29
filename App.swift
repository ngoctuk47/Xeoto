import SwiftUI

let vn = Locale(identifier: "vi_VN")
func tien(_ n: Int) -> String { n.formatted(.currency(code: "VND").locale(vn)) }

final class Kho: ObservableObject {
    private let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("data.json")
    @Published var ds: [Khoan] = []
    @Published var loi: String?

    init() {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        do {
            ds = try JSONDecoder().decode([Khoan].self, from: Data(contentsOf: url))
        } catch {
            // Giữ lại file hỏng để lần lưu sau không ghi đè mất dữ liệu.
            let bak = url.appendingPathExtension("\(Int(Date().timeIntervalSince1970)).bak")
            try? FileManager.default.moveItem(at: url, to: bak)
            loi = "Không đọc được dữ liệu cũ, đã giữ lại bản sao."
        }
    }

    func luu() {
        do { try JSONEncoder().encode(ds).write(to: url, options: .atomic) }
        catch { loi = "Không lưu được: \(error.localizedDescription)" }
    }
}

@main
struct XeOToApp: App {
    var body: some Scene {
        WindowGroup { ManHinhChinh().environment(\.locale, vn) }
    }
}

struct ManHinhChinh: View {
    @StateObject private var kho = Kho()
    @State private var xemThu = false
    @State private var dangThem = false

    var body: some View {
        let loaiXem = xemThu ? [Loai.thu] : Loai.chi
        NavigationStack {
            List {
                Section("Tổng kết") {
                    LabeledContent("Tổng thu", value: tien(tong(kho.ds, [.thu])))
                    LabeledContent("Tổng chi", value: tien(tong(kho.ds, Loai.chi)))
                    LabeledContent("Còn lại", value: tien(tong(kho.ds, [.thu]) - tong(kho.ds, Loai.chi)))
                        .bold()
                }
                Picker("Mục", selection: $xemThu) {
                    Text("Chi").tag(false)
                    Text("Thu").tag(true)
                }
                .pickerStyle(.segmented)
                if !xemThu {
                    Section("Chi theo loại") {
                        ForEach(Loai.chi) { LabeledContent($0.rawValue, value: tien(tong(kho.ds, [$0]))) }
                    }
                }
                Section(xemThu ? "Các khoản thu" : "Các khoản chi") {
                    let hien = kho.ds.filter { loaiXem.contains($0.loai) }.sorted { $0.ngay > $1.ngay }
                    ForEach(hien) { k in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(k.ghiChu.isEmpty ? k.loai.rawValue : k.ghiChu)
                                Text("\(k.loai.rawValue) · \(k.ngay.formatted(.dateTime.day().month().year().locale(vn)))")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(tien(k.soTien))
                        }
                    }
                    .onDelete { viTri in
                        let xoa = Set(viTri.map { hien[$0].id })
                        kho.ds.removeAll { xoa.contains($0.id) }
                        kho.luu()
                    }
                }
            }
            .navigationTitle("Xe ô tô")
            .toolbar {
                Button { dangThem = true } label: { Label("Thêm", systemImage: "plus") }
            }
            .sheet(isPresented: $dangThem) {
                ThemKhoan(laThu: xemThu) { kho.ds.append($0); kho.luu() }
            }
            .alert("Lỗi", isPresented: Binding(get: { kho.loi != nil }, set: { if !$0 { kho.loi = nil } })) {
                Button("OK") {}
            } message: { Text(kho.loi ?? "") }
        }
    }
}

struct ThemKhoan: View {
    let laThu: Bool
    let xong: (Khoan) -> Void
    @Environment(\.dismiss) private var dong
    @State private var loai = Loai.xang
    @State private var soTien = ""
    @State private var ngay = Date()
    @State private var ghiChu = ""

    var body: some View {
        let so = Int(soTien.filter { $0 != "." }) ?? 0
        let hopLe = so > 0 && so <= 1_000_000_000_000
        NavigationStack {
            Form {
                if !laThu {
                    Picker("Loại chi", selection: $loai) {
                        ForEach(Loai.chi) { Text($0.rawValue).tag($0) }
                    }
                }
                TextField("Số tiền (đồng)", text: $soTien).keyboardType(.numberPad)
                if hopLe { Text(tien(so)).foregroundStyle(.secondary) }
                DatePicker("Ngày", selection: $ngay, displayedComponents: .date)
                TextField("Ghi chú", text: $ghiChu)
            }
            .navigationTitle(laThu ? "Thêm khoản thu" : "Thêm khoản chi")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Hủy") { dong() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        xong(Khoan(loai: laThu ? .thu : loai, soTien: so, ngay: ngay, ghiChu: ghiChu))
                        dong()
                    }
                    .disabled(!hopLe)
                }
            }
        }
    }
}
