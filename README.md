# Ngnhuunhan · Blox Việt Demo

Gói demo tiếng Việt gồm menu Roblox có **Auto Farm**, map thử trong Roblox Studio và trang mô phỏng trên trình duyệt.

Trên kho GitHub, tải **Ngnhuunhan-demo.zip** để lấy trọn bộ thư mục bên dưới. Bản web và map tải nhanh được đặt ở gốc kho.

## Mở trang web trên máy

Mở **docs/index.html** để xem ngay. Nếu máy có Node.js, bạn cũng có thể nhấp đúp **MO-WEB.cmd**, giữ cửa sổ đang chạy rồi mở địa chỉ sau.

```text
http://127.0.0.1:8765/
```

Trang web mô phỏng thao tác bằng JavaScript. Mỗi hình nộm có 100 HP. Hạ một hình nộm nhận 20 XP và 10 vàng trong phiên thử.

## Mở map Roblox Studio

1. Mở `roblox/Ngnhuunhan.rbxlx` bằng Roblox Studio.
2. Nhấn **Play** để nhân vật xuất hiện và menu tiếng Việt tự mở.
3. Bật **Auto Farm** để nhân vật tự tìm và đánh NPC trong khu tập, nhận XP/vàng và tiếp tục với NPC kế tiếp.
4. Thử chạy nhanh, nhảy cao, thu gọn và khôi phục. **Khôi phục & dừng farm**, đóng menu hoặc hồi sinh đều dừng Auto Farm.
5. Dừng Play để quay về chỉnh sửa.

Map chứa sẵn LocalScript; không cần loader, executor hoặc bật HTTP/loadstring để thử trong Studio. Roblox Studio chưa được dùng để chạy kiểm tra trực tiếp trong phiên tạo gói này.

Auto Farm hoạt động trong **map Ngnhuunhan**: máy chủ của map tự chọn NPC, tính sát thương và cộng thưởng. Thưởng chỉ dùng trong phiên chơi này; NPC sẽ tự hồi sinh. Khi nhân vật hồi sinh, bật lại Auto Farm nếu muốn tiếp tục. Trang web có bản mô phỏng hành vi tương tự để bấm thử.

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

Menu chỉ mở trong Roblox Studio hoặc sân thử Ngnhuunhan có máy chủ đi kèm. Auto Farm chỉ hoạt động với NPC của map demo. Bản demo không điều khiển Blox Fruits.
