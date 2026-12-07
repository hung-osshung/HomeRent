-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Máy chủ: 127.0.0.1
-- Thời gian đã tạo: Th12 07, 2026 lúc 06:36 PM
-- Phiên bản máy phục vụ: 10.4.32-MariaDB
-- Phiên bản PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Cơ sở dữ liệu: `homerent`
--

DELIMITER $$
--
-- Thủ tục
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_gan_quyen_vai_tro` (IN `p_ten_vai_tro` VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_ten_quyen` VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_nguoi_thuc_hien` INT UNSIGNED)   BEGIN
  DECLARE v_vt INT UNSIGNED;
  DECLARE v_q INT UNSIGNED;

  IF fn_co_quyen(p_nguoi_thuc_hien,'QUAN_LY_QUYEN') = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bạn không có quyền QUAN_LY_QUYEN';
  END IF;
  SELECT ma_vai_tro INTO v_vt FROM vai_tro WHERE ten_vai_tro = p_ten_vai_tro;
  SELECT ma_quyen   INTO v_q  FROM quyen   WHERE ten_quyen   = p_ten_quyen;
  IF v_vt IS NULL OR v_q IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vai trò hoặc quyền không tồn tại';
  END IF;
  IF EXISTS (SELECT 1 FROM vai_tro_quyen WHERE ma_vai_tro = v_vt AND ma_quyen = v_q) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vai trò đã có quyền này';
  END IF;

  SET @nguoi_thuc_hien = p_nguoi_thuc_hien;
  INSERT INTO vai_tro_quyen(ma_vai_tro,ma_quyen) VALUES (v_vt,v_q);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_gan_vai_tro` (IN `p_ma_nguoi_dung` INT UNSIGNED, IN `p_ten_vai_tro` VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_nguoi_thuc_hien` INT UNSIGNED)   BEGIN
  DECLARE v_ma_vai_tro INT UNSIGNED;

  IF fn_co_quyen(p_nguoi_thuc_hien,'GAN_VAI_TRO') = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bạn không có quyền GAN_VAI_TRO';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM nguoi_dung WHERE ma_nguoi_dung = p_ma_nguoi_dung) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Người dùng không tồn tại';
  END IF;
  SELECT ma_vai_tro INTO v_ma_vai_tro FROM vai_tro WHERE ten_vai_tro = p_ten_vai_tro;
  IF v_ma_vai_tro IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vai trò không tồn tại';
  END IF;
  IF EXISTS (SELECT 1 FROM nguoi_dung_vai_tro
             WHERE ma_nguoi_dung = p_ma_nguoi_dung AND ma_vai_tro = v_ma_vai_tro) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Người dùng đã có vai trò này';
  END IF;

  SET @nguoi_thuc_hien = p_nguoi_thuc_hien;
  INSERT INTO nguoi_dung_vai_tro(ma_nguoi_dung,ma_vai_tro) VALUES (p_ma_nguoi_dung,v_ma_vai_tro);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_go_quyen_vai_tro` (IN `p_ten_vai_tro` VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_ten_quyen` VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_nguoi_thuc_hien` INT UNSIGNED)   BEGIN
  DECLARE v_vt INT UNSIGNED;
  DECLARE v_q INT UNSIGNED;

  IF fn_co_quyen(p_nguoi_thuc_hien,'QUAN_LY_QUYEN') = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bạn không có quyền QUAN_LY_QUYEN';
  END IF;
  SELECT ma_vai_tro INTO v_vt FROM vai_tro WHERE ten_vai_tro = p_ten_vai_tro;
  SELECT ma_quyen   INTO v_q  FROM quyen   WHERE ten_quyen   = p_ten_quyen;
  IF v_vt IS NULL OR v_q IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vai trò hoặc quyền không tồn tại';
  END IF;

  SET @nguoi_thuc_hien = p_nguoi_thuc_hien;
  DELETE FROM vai_tro_quyen WHERE ma_vai_tro = v_vt AND ma_quyen = v_q;
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vai trò không có quyền này';
  END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_go_vai_tro` (IN `p_ma_nguoi_dung` INT UNSIGNED, IN `p_ten_vai_tro` VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_nguoi_thuc_hien` INT UNSIGNED)   BEGIN
  DECLARE v_ma_vai_tro INT UNSIGNED;

  IF fn_co_quyen(p_nguoi_thuc_hien,'GAN_VAI_TRO') = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bạn không có quyền GAN_VAI_TRO';
  END IF;
  SELECT ma_vai_tro INTO v_ma_vai_tro FROM vai_tro WHERE ten_vai_tro = p_ten_vai_tro;
  IF v_ma_vai_tro IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vai trò không tồn tại';
  END IF;

  SET @nguoi_thuc_hien = p_nguoi_thuc_hien;
  DELETE FROM nguoi_dung_vai_tro
  WHERE ma_nguoi_dung = p_ma_nguoi_dung AND ma_vai_tro = v_ma_vai_tro;
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Người dùng không có vai trò này';
  END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_khoa_mo_khoa` (IN `p_ma_nguoi_dung` INT UNSIGNED, IN `p_khoa` TINYINT, IN `p_nguoi_thuc_hien` INT UNSIGNED)   BEGIN
  IF fn_co_quyen(p_nguoi_thuc_hien,'KHOA_MO_KHOA_NGUOI_DUNG') = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bạn không có quyền KHOA_MO_KHOA_NGUOI_DUNG';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM nguoi_dung WHERE ma_nguoi_dung = p_ma_nguoi_dung) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Người dùng không tồn tại';
  END IF;

  SET @nguoi_thuc_hien = p_nguoi_thuc_hien;
  UPDATE nguoi_dung
  SET trang_thai = IF(p_khoa = 1, 'KHOA', 'HOAT_DONG')
  WHERE ma_nguoi_dung = p_ma_nguoi_dung;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kiem_tra_quyen` (IN `p_email` VARCHAR(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_ten_quyen` VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci)   BEGIN
  SELECT nd.email, p_ten_quyen AS quyen,
         fn_co_quyen(nd.ma_nguoi_dung, p_ten_quyen) AS co_quyen
  FROM nguoi_dung nd
  WHERE nd.email = p_email;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_lay_quyen_nguoi_dung` (IN `p_ma_nguoi_dung` INT UNSIGNED)   BEGIN
  SELECT DISTINCT ten_quyen
  FROM v_quyen_nguoi_dung
  WHERE ma_nguoi_dung = p_ma_nguoi_dung
  ORDER BY ten_quyen;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_them_nguoi_dung` (IN `p_ho_ten` VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_email` VARCHAR(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_sdt` VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_mat_khau_hash` VARCHAR(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_ten_vai_tro` VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_nguoi_thuc_hien` INT UNSIGNED)   BEGIN
  DECLARE v_ma_vai_tro INT UNSIGNED;
  DECLARE v_ma_moi INT UNSIGNED;

  IF p_nguoi_thuc_hien IS NOT NULL AND fn_co_quyen(p_nguoi_thuc_hien,'THEM_NGUOI_DUNG') = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bạn không có quyền THEM_NGUOI_DUNG';
  END IF;

  SELECT ma_vai_tro INTO v_ma_vai_tro FROM vai_tro
  WHERE ten_vai_tro = COALESCE(p_ten_vai_tro,'RENTER');
  IF v_ma_vai_tro IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vai trò không tồn tại';
  END IF;

  SET @nguoi_thuc_hien = p_nguoi_thuc_hien;
  INSERT INTO nguoi_dung(ho_ten,email,so_dien_thoai,mat_khau)
  VALUES (p_ho_ten,p_email,p_sdt,p_mat_khau_hash);
  SET v_ma_moi = LAST_INSERT_ID();
  INSERT INTO nguoi_dung_vai_tro(ma_nguoi_dung,ma_vai_tro) VALUES (v_ma_moi,v_ma_vai_tro);
  SELECT v_ma_moi AS ma_nguoi_dung_moi;
END$$

--
-- Các hàm
--
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_co_quyen` (`p_ma_nguoi_dung` INT UNSIGNED, `p_ten_quyen` VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci) RETURNS TINYINT(1) READS SQL DATA BEGIN
  DECLARE v_dem INT DEFAULT 0;
  SELECT COUNT(*) INTO v_dem
  FROM nguoi_dung nd
  JOIN nguoi_dung_vai_tro ndvt ON ndvt.ma_nguoi_dung = nd.ma_nguoi_dung
  JOIN vai_tro_quyen vtq ON vtq.ma_vai_tro = ndvt.ma_vai_tro
  JOIN quyen q ON q.ma_quyen = vtq.ma_quyen
  WHERE nd.ma_nguoi_dung = p_ma_nguoi_dung
    AND nd.trang_thai = 'HOAT_DONG'
    AND q.ten_quyen = p_ten_quyen;
  RETURN IF(v_dem > 0, 1, 0);
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `fn_co_vai_tro` (`p_ma_nguoi_dung` INT UNSIGNED, `p_ten_vai_tro` VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci) RETURNS TINYINT(1) READS SQL DATA BEGIN
  DECLARE v_dem INT DEFAULT 0;
  SELECT COUNT(*) INTO v_dem
  FROM nguoi_dung_vai_tro ndvt
  JOIN vai_tro vt ON vt.ma_vai_tro = ndvt.ma_vai_tro
  WHERE ndvt.ma_nguoi_dung = p_ma_nguoi_dung AND vt.ten_vai_tro = p_ten_vai_tro;
  RETURN IF(v_dem > 0, 1, 0);
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `nguoi_dung`
--

CREATE TABLE `nguoi_dung` (
  `ma_nguoi_dung` int(10) UNSIGNED NOT NULL,
  `ho_ten` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `so_dien_thoai` varchar(20) DEFAULT NULL,
  `mat_khau` varchar(255) NOT NULL,
  `trang_thai` enum('HOAT_DONG','KHOA') NOT NULL DEFAULT 'HOAT_DONG',
  `ngay_tao` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `nguoi_dung`
--

INSERT INTO `nguoi_dung` (`ma_nguoi_dung`, `ho_ten`, `email`, `so_dien_thoai`, `mat_khau`, `trang_thai`, `ngay_tao`) VALUES
(13, 'Quan Tri Vien', 'admin@homerent.vn', '0900000001', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'HOAT_DONG', '2026-12-07 17:29:30'),
(14, 'Quan Ly', 'manager@homerent.vn', '0900000002', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'HOAT_DONG', '2026-12-07 17:29:30'),
(15, 'Nhan Vien', 'staff@homerent.vn', '0900000003', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'HOAT_DONG', '2026-12-07 17:29:30'),
(16, 'Chu Nha', 'landlord@homerent.vn', '0900000004', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'HOAT_DONG', '2026-12-07 17:29:30'),
(17, 'Nguoi Thue', 'renter@homerent.vn', '0900000005', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'HOAT_DONG', '2026-12-07 17:29:30'),
(18, 'Tai Khoan Bi Khoa', 'locked@homerent.vn', '0900000006', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'KHOA', '2026-12-07 17:29:30');

--
-- Bẫy `nguoi_dung`
--
DELIMITER $$
CREATE TRIGGER `trg_nd_au_log` AFTER UPDATE ON `nguoi_dung` FOR EACH ROW BEGIN
  IF OLD.trang_thai <> NEW.trang_thai THEN
    INSERT INTO nhat_ky_phan_quyen(ma_nguoi_thuc_hien,hanh_dong,doi_tuong,chi_tiet)
    VALUES (@nguoi_thuc_hien,
            IF(NEW.trang_thai='KHOA','KHOA_NGUOI_DUNG','MO_KHOA_NGUOI_DUNG'),
            'nguoi_dung',
            CONCAT(IF(NEW.trang_thai='KHOA','Khóa ','Mở khóa '),NEW.email));
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_nd_bi_chuan_hoa` BEFORE INSERT ON `nguoi_dung` FOR EACH ROW BEGIN
  SET NEW.email = LOWER(TRIM(NEW.email));
  SET NEW.ho_ten = TRIM(NEW.ho_ten);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_nd_bu_khoa_admin` BEFORE UPDATE ON `nguoi_dung` FOR EACH ROW BEGIN
  DECLARE v_admin INT UNSIGNED;
  DECLARE v_dem INT DEFAULT 0;
  IF OLD.trang_thai = 'HOAT_DONG' AND NEW.trang_thai = 'KHOA' THEN
    SELECT ma_vai_tro INTO v_admin FROM vai_tro WHERE ten_vai_tro = 'ADMIN';
    IF EXISTS (SELECT 1 FROM nguoi_dung_vai_tro
               WHERE ma_nguoi_dung = OLD.ma_nguoi_dung AND ma_vai_tro = v_admin) THEN
      SELECT COUNT(*) INTO v_dem
      FROM nguoi_dung nd
      JOIN nguoi_dung_vai_tro ndvt ON ndvt.ma_nguoi_dung = nd.ma_nguoi_dung
      WHERE ndvt.ma_vai_tro = v_admin AND nd.trang_thai = 'HOAT_DONG';
      IF v_dem <= 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không thể khóa quản trị viên cuối cùng';
      END IF;
    END IF;
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `nguoi_dung_vai_tro`
--

CREATE TABLE `nguoi_dung_vai_tro` (
  `ma_nguoi_dung` int(10) UNSIGNED NOT NULL,
  `ma_vai_tro` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `nguoi_dung_vai_tro`
--

INSERT INTO `nguoi_dung_vai_tro` (`ma_nguoi_dung`, `ma_vai_tro`) VALUES
(13, 1),
(14, 2),
(15, 3),
(16, 4),
(17, 5),
(18, 5);

--
-- Bẫy `nguoi_dung_vai_tro`
--
DELIMITER $$
CREATE TRIGGER `trg_ndvt_ad_log` AFTER DELETE ON `nguoi_dung_vai_tro` FOR EACH ROW BEGIN
  DECLARE v_email VARCHAR(150);
  DECLARE v_vt VARCHAR(50);
  SELECT email INTO v_email FROM nguoi_dung WHERE ma_nguoi_dung = OLD.ma_nguoi_dung;
  SELECT ten_vai_tro INTO v_vt FROM vai_tro WHERE ma_vai_tro = OLD.ma_vai_tro;
  INSERT INTO nhat_ky_phan_quyen(ma_nguoi_thuc_hien,hanh_dong,doi_tuong,chi_tiet)
  VALUES (@nguoi_thuc_hien,'GO_VAI_TRO','nguoi_dung',CONCAT('Gỡ vai trò ',v_vt,' của ',v_email));
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_ndvt_ai_log` AFTER INSERT ON `nguoi_dung_vai_tro` FOR EACH ROW BEGIN
  DECLARE v_email VARCHAR(150);
  DECLARE v_vt VARCHAR(50);
  SELECT email INTO v_email FROM nguoi_dung WHERE ma_nguoi_dung = NEW.ma_nguoi_dung;
  SELECT ten_vai_tro INTO v_vt FROM vai_tro WHERE ma_vai_tro = NEW.ma_vai_tro;
  INSERT INTO nhat_ky_phan_quyen(ma_nguoi_thuc_hien,hanh_dong,doi_tuong,chi_tiet)
  VALUES (@nguoi_thuc_hien,'GAN_VAI_TRO','nguoi_dung',CONCAT('Gán vai trò ',v_vt,' cho ',v_email));
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_ndvt_bd_giu_admin` BEFORE DELETE ON `nguoi_dung_vai_tro` FOR EACH ROW BEGIN
  DECLARE v_admin INT UNSIGNED;
  DECLARE v_dem INT DEFAULT 0;
  SELECT ma_vai_tro INTO v_admin FROM vai_tro WHERE ten_vai_tro = 'ADMIN';
  IF OLD.ma_vai_tro = v_admin THEN
    SELECT COUNT(*) INTO v_dem FROM nguoi_dung_vai_tro WHERE ma_vai_tro = v_admin;
    IF v_dem <= 1 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không thể gỡ vai trò ADMIN của quản trị viên cuối cùng';
    END IF;
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `nhat_ky_phan_quyen`
--

CREATE TABLE `nhat_ky_phan_quyen` (
  `ma_nhat_ky` int(10) UNSIGNED NOT NULL,
  `ma_nguoi_thuc_hien` int(10) UNSIGNED DEFAULT NULL,
  `hanh_dong` varchar(50) NOT NULL,
  `doi_tuong` varchar(50) NOT NULL,
  `chi_tiet` varchar(255) NOT NULL,
  `thoi_gian` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `nhat_ky_phan_quyen`
--

INSERT INTO `nhat_ky_phan_quyen` (`ma_nhat_ky`, `ma_nguoi_thuc_hien`, `hanh_dong`, `doi_tuong`, `chi_tiet`, `thoi_gian`) VALUES
(8, NULL, 'GAN_VAI_TRO', 'nguoi_dung', 'Gán vai trò ADMIN cho admin@homerent.vn', '2026-12-07 17:29:30'),
(9, NULL, 'GAN_VAI_TRO', 'nguoi_dung', 'Gán vai trò MANAGER cho manager@homerent.vn', '2026-12-07 17:29:30'),
(10, NULL, 'GAN_VAI_TRO', 'nguoi_dung', 'Gán vai trò STAFF cho staff@homerent.vn', '2026-12-07 17:29:30'),
(11, NULL, 'GAN_VAI_TRO', 'nguoi_dung', 'Gán vai trò LANDLORD cho landlord@homerent.vn', '2026-12-07 17:29:31'),
(12, NULL, 'GAN_VAI_TRO', 'nguoi_dung', 'Gán vai trò RENTER cho renter@homerent.vn', '2026-12-07 17:29:31'),
(13, NULL, 'GAN_VAI_TRO', 'nguoi_dung', 'Gán vai trò RENTER cho locked@homerent.vn', '2026-12-07 17:29:31');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `quyen`
--

CREATE TABLE `quyen` (
  `ma_quyen` int(10) UNSIGNED NOT NULL,
  `ten_quyen` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `quyen`
--

INSERT INTO `quyen` (`ma_quyen`, `ten_quyen`) VALUES
(10, 'AN_HIEN_TIN'),
(16, 'GAN_VAI_TRO'),
(11, 'GUI_YEU_CAU'),
(18, 'GUI_YEU_CAU_HO_TRO'),
(17, 'HUY_YEU_CAU'),
(4, 'KHOA_MO_KHOA_NGUOI_DUNG'),
(15, 'QUAN_LY_QUYEN'),
(6, 'QUAN_LY_VAI_TRO'),
(3, 'SUA_NGUOI_DUNG'),
(9, 'SUA_TIN'),
(2, 'THEM_NGUOI_DUNG'),
(8, 'THEM_TIN'),
(1, 'XEM_NGUOI_DUNG'),
(14, 'XEM_QUYEN'),
(7, 'XEM_TIN'),
(5, 'XEM_VAI_TRO'),
(12, 'XEM_YEU_CAU'),
(19, 'XEM_YEU_CAU_HO_TRO'),
(21, 'XEM_YEU_CAU_HO_TRO_CUA_MINH'),
(13, 'XU_LY_YEU_CAU'),
(20, 'XU_LY_YEU_CAU_HO_TRO');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `vai_tro`
--

CREATE TABLE `vai_tro` (
  `ma_vai_tro` int(10) UNSIGNED NOT NULL,
  `ten_vai_tro` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `vai_tro`
--

INSERT INTO `vai_tro` (`ma_vai_tro`, `ten_vai_tro`) VALUES
(1, 'ADMIN'),
(4, 'LANDLORD'),
(2, 'MANAGER'),
(5, 'RENTER'),
(3, 'STAFF');

--
-- Bẫy `vai_tro`
--
DELIMITER $$
CREATE TRIGGER `trg_vt_bd_vai_tro_he_thong` BEFORE DELETE ON `vai_tro` FOR EACH ROW BEGIN
  IF OLD.ten_vai_tro IN ('ADMIN','MANAGER','STAFF','LANDLORD','RENTER') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không được xóa vai trò hệ thống';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `vai_tro_quyen`
--

CREATE TABLE `vai_tro_quyen` (
  `ma_vai_tro` int(10) UNSIGNED NOT NULL,
  `ma_quyen` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `vai_tro_quyen`
--

INSERT INTO `vai_tro_quyen` (`ma_vai_tro`, `ma_quyen`) VALUES
(1, 1),
(1, 2),
(1, 3),
(1, 4),
(1, 5),
(1, 6),
(1, 7),
(1, 8),
(1, 9),
(1, 10),
(1, 11),
(1, 12),
(1, 13),
(1, 14),
(1, 15),
(1, 16),
(1, 17),
(1, 18),
(1, 19),
(1, 20),
(1, 21),
(2, 1),
(2, 7),
(2, 12),
(2, 18),
(2, 21),
(3, 1),
(3, 7),
(3, 12),
(3, 18),
(3, 19),
(3, 20),
(3, 21),
(4, 7),
(4, 8),
(4, 9),
(4, 10),
(4, 12),
(4, 13),
(4, 18),
(4, 21),
(5, 7),
(5, 11),
(5, 12),
(5, 17),
(5, 18),
(5, 21);

--
-- Bẫy `vai_tro_quyen`
--
DELIMITER $$
CREATE TRIGGER `trg_vtq_ad_log` AFTER DELETE ON `vai_tro_quyen` FOR EACH ROW BEGIN
  DECLARE v_vt VARCHAR(50);
  DECLARE v_q VARCHAR(100);
  SELECT ten_vai_tro INTO v_vt FROM vai_tro WHERE ma_vai_tro = OLD.ma_vai_tro;
  SELECT ten_quyen INTO v_q FROM quyen WHERE ma_quyen = OLD.ma_quyen;
  INSERT INTO nhat_ky_phan_quyen(ma_nguoi_thuc_hien,hanh_dong,doi_tuong,chi_tiet)
  VALUES (@nguoi_thuc_hien,'GO_QUYEN','vai_tro',CONCAT('Gỡ quyền ',v_q,' khỏi vai trò ',v_vt));
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_vtq_ai_log` AFTER INSERT ON `vai_tro_quyen` FOR EACH ROW BEGIN
  DECLARE v_vt VARCHAR(50);
  DECLARE v_q VARCHAR(100);
  SELECT ten_vai_tro INTO v_vt FROM vai_tro WHERE ma_vai_tro = NEW.ma_vai_tro;
  SELECT ten_quyen INTO v_q FROM quyen WHERE ma_quyen = NEW.ma_quyen;
  INSERT INTO nhat_ky_phan_quyen(ma_nguoi_thuc_hien,hanh_dong,doi_tuong,chi_tiet)
  VALUES (@nguoi_thuc_hien,'GAN_QUYEN','vai_tro',CONCAT('Thêm quyền ',v_q,' cho vai trò ',v_vt));
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_vtq_bd_giu_quyen_admin` BEFORE DELETE ON `vai_tro_quyen` FOR EACH ROW BEGIN
  DECLARE v_admin INT UNSIGNED;
  SELECT ma_vai_tro INTO v_admin FROM vai_tro WHERE ten_vai_tro = 'ADMIN';
  IF OLD.ma_vai_tro = v_admin THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không được gỡ quyền của vai trò ADMIN';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Cấu trúc đóng vai cho view `v_ma_tran_phan_quyen`
-- (See below for the actual view)
--
CREATE TABLE `v_ma_tran_phan_quyen` (
`ma_quyen` int(10) unsigned
,`ten_quyen` varchar(100)
,`ADMIN` varchar(1)
,`MANAGER` varchar(1)
,`STAFF` varchar(1)
,`LANDLORD` varchar(1)
,`RENTER` varchar(1)
);

-- --------------------------------------------------------

--
-- Cấu trúc đóng vai cho view `v_nguoi_dung_vai_tro`
-- (See below for the actual view)
--
CREATE TABLE `v_nguoi_dung_vai_tro` (
`ma_nguoi_dung` int(10) unsigned
,`ho_ten` varchar(100)
,`email` varchar(150)
,`trang_thai` enum('HOAT_DONG','KHOA')
,`cac_vai_tro` mediumtext
);

-- --------------------------------------------------------

--
-- Cấu trúc đóng vai cho view `v_nhat_ky_phan_quyen`
-- (See below for the actual view)
--
CREATE TABLE `v_nhat_ky_phan_quyen` (
`ma_nhat_ky` int(10) unsigned
,`thoi_gian` timestamp
,`nguoi_thuc_hien` varchar(150)
,`hanh_dong` varchar(50)
,`doi_tuong` varchar(50)
,`chi_tiet` varchar(255)
);

-- --------------------------------------------------------

--
-- Cấu trúc đóng vai cho view `v_quyen_nguoi_dung`
-- (See below for the actual view)
--
CREATE TABLE `v_quyen_nguoi_dung` (
`ma_nguoi_dung` int(10) unsigned
,`email` varchar(150)
,`ten_vai_tro` varchar(50)
,`ma_quyen` int(10) unsigned
,`ten_quyen` varchar(100)
);

-- --------------------------------------------------------

--
-- Cấu trúc cho view `v_ma_tran_phan_quyen`
--
DROP TABLE IF EXISTS `v_ma_tran_phan_quyen`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_ma_tran_phan_quyen`  AS SELECT `q`.`ma_quyen` AS `ma_quyen`, `q`.`ten_quyen` AS `ten_quyen`, max(case when `vt`.`ten_vai_tro` = 'ADMIN' then 'X' else '' end) AS `ADMIN`, max(case when `vt`.`ten_vai_tro` = 'MANAGER' then 'X' else '' end) AS `MANAGER`, max(case when `vt`.`ten_vai_tro` = 'STAFF' then 'X' else '' end) AS `STAFF`, max(case when `vt`.`ten_vai_tro` = 'LANDLORD' then 'X' else '' end) AS `LANDLORD`, max(case when `vt`.`ten_vai_tro` = 'RENTER' then 'X' else '' end) AS `RENTER` FROM ((`quyen` `q` left join `vai_tro_quyen` `vtq` on(`vtq`.`ma_quyen` = `q`.`ma_quyen`)) left join `vai_tro` `vt` on(`vt`.`ma_vai_tro` = `vtq`.`ma_vai_tro`)) GROUP BY `q`.`ma_quyen`, `q`.`ten_quyen` ;

-- --------------------------------------------------------

--
-- Cấu trúc cho view `v_nguoi_dung_vai_tro`
--
DROP TABLE IF EXISTS `v_nguoi_dung_vai_tro`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_nguoi_dung_vai_tro`  AS SELECT `nd`.`ma_nguoi_dung` AS `ma_nguoi_dung`, `nd`.`ho_ten` AS `ho_ten`, `nd`.`email` AS `email`, `nd`.`trang_thai` AS `trang_thai`, group_concat(`vt`.`ten_vai_tro` order by `vt`.`ma_vai_tro` ASC separator ', ') AS `cac_vai_tro` FROM ((`nguoi_dung` `nd` left join `nguoi_dung_vai_tro` `ndvt` on(`ndvt`.`ma_nguoi_dung` = `nd`.`ma_nguoi_dung`)) left join `vai_tro` `vt` on(`vt`.`ma_vai_tro` = `ndvt`.`ma_vai_tro`)) GROUP BY `nd`.`ma_nguoi_dung`, `nd`.`ho_ten`, `nd`.`email`, `nd`.`trang_thai` ;

-- --------------------------------------------------------

--
-- Cấu trúc cho view `v_nhat_ky_phan_quyen`
--
DROP TABLE IF EXISTS `v_nhat_ky_phan_quyen`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_nhat_ky_phan_quyen`  AS SELECT `nk`.`ma_nhat_ky` AS `ma_nhat_ky`, `nk`.`thoi_gian` AS `thoi_gian`, `nd`.`email` AS `nguoi_thuc_hien`, `nk`.`hanh_dong` AS `hanh_dong`, `nk`.`doi_tuong` AS `doi_tuong`, `nk`.`chi_tiet` AS `chi_tiet` FROM (`nhat_ky_phan_quyen` `nk` left join `nguoi_dung` `nd` on(`nd`.`ma_nguoi_dung` = `nk`.`ma_nguoi_thuc_hien`)) ;

-- --------------------------------------------------------

--
-- Cấu trúc cho view `v_quyen_nguoi_dung`
--
DROP TABLE IF EXISTS `v_quyen_nguoi_dung`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_quyen_nguoi_dung`  AS SELECT DISTINCT `nd`.`ma_nguoi_dung` AS `ma_nguoi_dung`, `nd`.`email` AS `email`, `vt`.`ten_vai_tro` AS `ten_vai_tro`, `q`.`ma_quyen` AS `ma_quyen`, `q`.`ten_quyen` AS `ten_quyen` FROM ((((`nguoi_dung` `nd` join `nguoi_dung_vai_tro` `ndvt` on(`ndvt`.`ma_nguoi_dung` = `nd`.`ma_nguoi_dung`)) join `vai_tro` `vt` on(`vt`.`ma_vai_tro` = `ndvt`.`ma_vai_tro`)) join `vai_tro_quyen` `vtq` on(`vtq`.`ma_vai_tro` = `vt`.`ma_vai_tro`)) join `quyen` `q` on(`q`.`ma_quyen` = `vtq`.`ma_quyen`)) WHERE `nd`.`trang_thai` = 'HOAT_DONG' ;

--
-- Chỉ mục cho các bảng đã đổ
--

--
-- Chỉ mục cho bảng `nguoi_dung`
--
ALTER TABLE `nguoi_dung`
  ADD PRIMARY KEY (`ma_nguoi_dung`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Chỉ mục cho bảng `nguoi_dung_vai_tro`
--
ALTER TABLE `nguoi_dung_vai_tro`
  ADD PRIMARY KEY (`ma_nguoi_dung`,`ma_vai_tro`),
  ADD KEY `fk_ndvt_vai_tro` (`ma_vai_tro`);

--
-- Chỉ mục cho bảng `nhat_ky_phan_quyen`
--
ALTER TABLE `nhat_ky_phan_quyen`
  ADD PRIMARY KEY (`ma_nhat_ky`),
  ADD KEY `idx_nk_thoi_gian` (`thoi_gian`),
  ADD KEY `idx_nk_nguoi` (`ma_nguoi_thuc_hien`);

--
-- Chỉ mục cho bảng `quyen`
--
ALTER TABLE `quyen`
  ADD PRIMARY KEY (`ma_quyen`),
  ADD UNIQUE KEY `ten_quyen` (`ten_quyen`);

--
-- Chỉ mục cho bảng `vai_tro`
--
ALTER TABLE `vai_tro`
  ADD PRIMARY KEY (`ma_vai_tro`),
  ADD UNIQUE KEY `ten_vai_tro` (`ten_vai_tro`);

--
-- Chỉ mục cho bảng `vai_tro_quyen`
--
ALTER TABLE `vai_tro_quyen`
  ADD PRIMARY KEY (`ma_vai_tro`,`ma_quyen`),
  ADD KEY `fk_vtq_quyen` (`ma_quyen`);

--
-- AUTO_INCREMENT cho các bảng đã đổ
--

--
-- AUTO_INCREMENT cho bảng `nguoi_dung`
--
ALTER TABLE `nguoi_dung`
  MODIFY `ma_nguoi_dung` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT cho bảng `nhat_ky_phan_quyen`
--
ALTER TABLE `nhat_ky_phan_quyen`
  MODIFY `ma_nhat_ky` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT cho bảng `quyen`
--
ALTER TABLE `quyen`
  MODIFY `ma_quyen` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- AUTO_INCREMENT cho bảng `vai_tro`
--
ALTER TABLE `vai_tro`
  MODIFY `ma_vai_tro` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Các ràng buộc cho các bảng đã đổ
--

--
-- Các ràng buộc cho bảng `nguoi_dung_vai_tro`
--
ALTER TABLE `nguoi_dung_vai_tro`
  ADD CONSTRAINT `fk_ndvt_nguoi_dung` FOREIGN KEY (`ma_nguoi_dung`) REFERENCES `nguoi_dung` (`ma_nguoi_dung`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_ndvt_vai_tro` FOREIGN KEY (`ma_vai_tro`) REFERENCES `vai_tro` (`ma_vai_tro`);

--
-- Các ràng buộc cho bảng `vai_tro_quyen`
--
ALTER TABLE `vai_tro_quyen`
  ADD CONSTRAINT `fk_vtq_quyen` FOREIGN KEY (`ma_quyen`) REFERENCES `quyen` (`ma_quyen`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_vtq_vai_tro` FOREIGN KEY (`ma_vai_tro`) REFERENCES `vai_tro` (`ma_vai_tro`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
