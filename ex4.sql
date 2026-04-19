create database BTVN_SS3;
use BTVN_SS3;

-- 1. Cầu trúc bảng đơn hàng hiện tại
CREATE TABLE ORDERS (
	OrderID INT PRIMARY KEY IDENTITY(1,1),
	CustomerName VARCHAR(100),
	OrderDate DATETIME,
	TotalAmount DECIMAL(18, 2),
	Status VARCHAR(20), -- 'Completed', 'Canceled', 'Pending'
	Giải pháp Soft Delete thường yêu cầu thêm cột này:
	IsDeleted BIT DEFAULT 0
);

-- 2. Dữ iệu thực te: Hon hop don hang thanh cong va don hang bi huy
INSERT INTO ORDERS (CustomerName, OrderDate, TotalAmount, Status) VALUES
(N'Nguyên Văn A', '2023-01-10', 500000, 'Completed' ),
(N'Khách hàng vẫng lai', '2023-02-15', 1200000, 'Canceled' ), -- "Rác" cần xử lý
(N'Trần Thị B', '2023-05-20', 300000, 'Canceled' ), -- "Rác" cân xử lý     
(N'Lê Văn C', '2024-01-05', 850000, 'Completed' );

-- 3. Vấn đề truy vắn chậm:
-- Môi khi tìm đơn hàng "Sống", hệ thong van phải quét qua đồng đơn "Hủy"
SELECT * FROM ORDERS WHERE Status = 'Completed';

-- Phân tích & Đề xuất giải pháp
-- Giải pháp 1: Hard Delete
-- Sử dụng lệnh DELETE FROM ORDERS WHERE Status = 'Canceled'. Toàn bộ các dòng dữ liệu bị hủy sẽ biến mất hoàn toàn khỏi ổ cứng.

-- Giải pháp 2: Archiving
-- Thay vì xóa bỏ, chúng ta di chuyển (Move) toàn bộ các đơn hàng bị hủy từ 5 năm trước sang một bảng khác có tên là ORDERS_HISTORY. Bảng chính ORDERS sẽ chỉ còn lại những đơn hàng "sạch" và đang hoạt động.

-- Bảng so sánh:
-- Tiêu chí				 |	Giải pháp 1: Hard Delete				   |	Giải pháp 2: Archiving (Khuyên dùng)
-- Giải phóng dung lượng |Tốt nhất (Dữ liệu mất đi hoàn toàn).		   |Tốt (Bảng chính nhẹ đi, dữ liệu chỉ chuyển sang bảng phụ).
-- Tốc độ truy vấn		 |Nhanh hơn rõ rệt vì bảng ít dòng.			   |Rất nhanh (Bảng chính chỉ chứa đơn hàng thành công).
-- Tính vẹn toàn lịch sử |Thảm họa. Kế toán không thể đối soát nếu cần.|Tuyệt vời. Dữ liệu vẫn còn đó, chỉ là nằm ở chỗ khác.
-- Khả năng khôi phục	 |Không thể (Trừ khi dùng Backup).			   |Tức thì (Chỉ cần truy vấn ở bảng History).

-- Thực thi giải pháp:
CREATE TABLE ORDERS_HISTORY (
    OrderID INT,
    CustomerName VARCHAR(100),
    OrderDate DATETIME,
    TotalAmount DECIMAL(18, 2),
    Status VARCHAR(20)
);

INSERT INTO ORDERS_HISTORY (OrderID, CustomerName, OrderDate, TotalAmount, Status)
SELECT OrderID, CustomerName, OrderDate, TotalAmount, Status
FROM ORDERS
WHERE Status = 'Canceled';

DELETE FROM ORDERS
WHERE Status = 'Canceled';