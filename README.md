# Ngnhuunhan · Blox Việt Demo

Gói demo tiếng Việt gồm menu client Roblox, map thử trong Roblox Studio và trang mô phỏng trên trình duyệt.

Trên kho GitHub, tải **Ngnhuunhan-demo.zip** để lấy trọn bộ thư mục bên dưới. Bản web và map tải nhanh được đặt ở gốc kho.

## Mở trang web trên máy

Nhấp đúp **MO-WEB.cmd** (máy cần có Node.js), giữ cửa sổ đang chạy rồi mở:

```text
http://127.0.0.1:8765/
```

Hoặc mở trực tiếp `docs/index.html`. Trang này mô phỏng thao tác bằng JavaScript, không thực thi Lua hay kết nối Blox Fruits.

## Mở map Roblox Studio

1. Mở `roblox/Ngnhuunhan.rbxlx` bằng Roblox Studio.
2. Nhấn **Play** để nhân vật xuất hiện và menu tiếng Việt tự mở.
3. Thử chạy nhanh, nhảy cao, thu gọn và khôi phục trong khu vực thử.
4. Dừng Play để quay về chỉnh sửa.

Map chứa sẵn LocalScript; không cần loader, executor hoặc bật HTTP/loadstring để thử trong Studio. Roblox Studio chưa được dùng để chạy kiểm tra trực tiếp trong phiên tạo gói này.

## URL script công khai

Kho: `NguyenHuuNhan2009/Ngnhuunhan`, nhánh `main`. URL raw đã được kiểm tra trả về đúng mã gốc.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/NguyenHuuNhan2009/Ngnhuunhan/main/blox-viet-demo.lua"))()
```

Loader chỉ dùng trong môi trường client có hỗ trợ các hàm đó. Với Studio, hãy dùng map hoặc LocalScript trong `StarterPlayer/StarterPlayerScripts`.

Trang web: `https://nguyenhuunhan2009.github.io/Ngnhuunhan/`. Nguồn GitHub Pages là nhánh `main`, thư mục `/(root)`; bản `index.html`, script và map nằm ở gốc kho để tải trực tiếp.

## Thành phần

- `blox-viet-demo.lua`: mã client gốc, không tải thư viện ngoài.
- `docs/index.html`: giao diện và mô phỏng trên web, không cần thư viện ngoài.
- `docs/blox-viet-demo.lua`: bản sao để tải từ GitHub Pages.
- `docs/Ngnhuunhan.rbxlx`: bản sao map để tải từ GitHub Pages.
- `roblox/Ngnhuunhan.rbxlx`: map thử chứa sẵn LocalScript.
- `serve.cjs`: máy chủ xem trước trên `127.0.0.1`.

Script sửa thông số ở phía client; trò chơi có thể ghi đè chúng. Chưa xác minh tương thích trong Blox Fruits.
