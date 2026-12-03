# BangBang Server Glossary

Thuật ngữ chuẩn dùng thống nhất trong mã nguồn Go và tài liệu của dự án **BangBang Server** (phục vụ Flash client qua Sixcube TCP, Flash Socket Policy và HTTP CAPI).

## Gameplay

- **Tank:** Xe tăng người chơi điều khiển; mỗi Tank có bộ kỹ năng và thông số riêng. *(Tránh dùng: hero, character — `Character` là nhân vật tài khoản, khác `Tank`.)*
- **Action:** Kỹ năng hoặc hành vi chiến đấu của một Tank. *(Tránh dùng: skill — trừ khi nói đến bảng dữ liệu `SkillTemplate`.)*
- **Arena:** Một trận đấu đang chạy trong bộ nhớ gồm bản đồ, các Tank, đạn, hazard và đối tượng bản đồ. *(Tránh dùng: battle room, map instance.)*
- **Bot AI:** Bộ điều khiển tự động cho một Tank không do người chơi điều khiển. *(Tránh dùng: NPC — `NPC` là đơn vị PvE/MapObject.)*
- **World Boss Round:** Một vòng boss toàn cục chung cho mọi người chơi, có bảng điểm và phần thưởng riêng.

## Người chơi & Xã hội

- **Profile:** Danh tính một người chơi ở phía server (tài khoản, nhân vật, dữ liệu sở hữu trong PostgreSQL). *(Tránh dùng: user, account khi nói về trạng thái game.)*
- **World:** Toàn bộ trạng thái chơi gắn với một Profile. *(Tránh dùng: save, savegame.)*
- **Room:** Nơi người chơi tập hợp, chỉnh đội hình và chọn Tank trước khi vào trận. *(Tránh dùng: lobby — `Lobby` là sảnh ngoài trận.)*
- **Match:** Một lượt chơi từ lúc vào Room tới lúc kết thúc Arena và ghi nhận kết quả/phần thưởng.
- **Ledger:** Sổ ghi bất biến mọi giao dịch kinh tế (cộng/trừ tiền tệ, vật phẩm) để đảm bảo idempotency và truy vết.
- **CCU:** Số người chơi trực tuyến đồng thời.

## Giao thức & Vận hành

- **Sixcube Protocol:** Giao thức nhị phân thời gian thực giữa Flash client và server qua Sixcube TCP (`:49119`, kèm Flash Socket Policy `:41843`) với header độ dài và `msgID`.
- **Session Lease:** Ràng buộc giữa phiên đăng nhập/HTTP token, Profile và kết nối Sixcube TCP đang hoạt động.
- **Reconnect Grace:** Khoảng thời gian (120 giây) trận đấu được giữ lại để người chơi mất kết nối có thể vào lại.
- **Admin Buff:** Công cụ quản trị chỉ mở trên loopback (`127.0.0.1`) để quản lý tài khoản, cấp vật phẩm/tiền tệ và bật/tắt log chẩn đoán.
- **Gamedata:** Bộ bảng dữ liệu tĩnh của game (Tank, kỹ năng, đạn, map, shop...) đọc từ `data/xmlpack/*.xml` và `data/gamedata/` (có kiểm tra SHA-256 manifest lúc khởi động).
