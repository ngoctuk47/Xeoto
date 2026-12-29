import Foundation

let ds = [Loai.thu, .xang, .sua].enumerated().map {
    Khoan(loai: $1, soTien: ($0 + 1) * 100, ngay: Date(), ghiChu: "")
}
precondition(tong(ds, [.thu]) == 100)
precondition(tong(ds, Loai.chi) == 500)
let lai = try! JSONDecoder().decode([Khoan].self, from: JSONEncoder().encode(ds))
precondition(lai.map(\.id) == ds.map(\.id))
print("OK")
