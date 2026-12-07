<?php
require_once "config/kiem_tra_quyen.php";
require_once "includes/helpers.php";

if (!daDangNhap()) { header("Location: login.php"); exit(); }
$xemND = kiemTraQuyen("XEM_NGUOI_DUNG");
$xemQ = kiemTraQuyen("XEM_QUYEN");
if (!$xemND && !$xemQ) { header("Location: index.php"); exit(); }

$toi = (int) $_SESSION["ma_nguoi_dung"];
$_SESSION["token"] ??= bin2hex(random_bytes(16));

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    if (!hash_equals($_SESSION["token"], $_POST["token"] ?? "")) { exit("Yêu cầu không hợp lệ"); }
    $viec = $_POST["viec"] ?? "";
    $id = (int) ($_POST["id"] ?? 0);

    // Mọi thao tác đều kiểm tra quyền lại ở phía máy chủ
    if ($viec === "vai_tro" && $id !== $toi) {
        yeuCauQuyen("GAN_VAI_TRO");
        $conn->begin_transaction();
        $conn->execute_query("DELETE FROM nguoi_dung_vai_tro WHERE ma_nguoi_dung=?", [$id]);
        $conn->execute_query("INSERT INTO nguoi_dung_vai_tro VALUES (?,?)", [$id, (int) $_POST["vai_tro"]]);
        $conn->commit();
    } elseif ($viec === "khoa" && $id !== $toi) {
        yeuCauQuyen("KHOA_MO_KHOA_NGUOI_DUNG");
        $conn->execute_query("UPDATE nguoi_dung SET trang_thai=IF(trang_thai='KHOA','HOAT_DONG','KHOA') WHERE ma_nguoi_dung=?", [$id]);
    } elseif ($viec === "quyen") {
        yeuCauQuyen("QUAN_LY_QUYEN");
        $conn->begin_transaction();
        // Giữ nguyên quyền ADMIN để không tự khóa hệ thống
        $conn->query("DELETE FROM vai_tro_quyen WHERE ma_vai_tro NOT IN (SELECT ma_vai_tro FROM vai_tro WHERE ten_vai_tro='ADMIN')");
        foreach ($_POST["q"] ?? [] as $cap) {
            [$v, $q] = array_map("intval", explode("-", $cap));
            $conn->execute_query("INSERT IGNORE INTO vai_tro_quyen VALUES (?,?)", [$v, $q]);
        }
        $conn->commit();
    }
    header("Location: quan_tri.php");
    exit();
}

$vaiTro = $conn->query("SELECT * FROM vai_tro ORDER BY ma_vai_tro")->fetch_all(MYSQLI_ASSOC);
$token = '<input type="hidden" name="token" value="' . $_SESSION["token"] . '">';
$page_title = "Quản trị phân quyền";
include "includes/head.php";
?>
<body>
<?php include "includes/header.php"; ?>
<style>.bang{width:100%;border-collapse:collapse}.bang td,.bang th{border:1px solid #ccd;padding:8px;text-align:left}.cuon{overflow-x:auto;margin-bottom:32px}</style>
<main id="noi-dung" class="section"><div class="container">

<?php if ($xemND): ?>
<h2>Người dùng</h2>
<div class="cuon"><table class="bang">
<tr><th>Họ tên</th><th>Email</th><th>Vai trò</th><th>Trạng thái</th></tr>
<?php
$ds = $conn->query("SELECT n.*, nv.ma_vai_tro, v.ten_vai_tro FROM nguoi_dung n
    LEFT JOIN nguoi_dung_vai_tro nv USING (ma_nguoi_dung) LEFT JOIN vai_tro v USING (ma_vai_tro) ORDER BY n.ma_nguoi_dung");
$gan = kiemTraQuyen("GAN_VAI_TRO");
$khoa = kiemTraQuyen("KHOA_MO_KHOA_NGUOI_DUNG");
foreach ($ds as $u): $khac = (int) $u["ma_nguoi_dung"] !== $toi; ?>
<tr>
    <td><?= e($u["ho_ten"]) ?></td>
    <td><?= e($u["email"]) ?></td>
    <td><?php if ($gan && $khac): ?>
        <form method="post"><?= $token ?><input type="hidden" name="viec" value="vai_tro"><input type="hidden" name="id" value="<?= $u["ma_nguoi_dung"] ?>">
        <select name="vai_tro"><?php foreach ($vaiTro as $v): ?><option value="<?= $v["ma_vai_tro"] ?>" <?= $v["ma_vai_tro"] == $u["ma_vai_tro"] ? "selected" : "" ?>><?= e($v["ten_vai_tro"]) ?></option><?php endforeach; ?></select>
        <button class="btn btn-primary btn-sm">Gán</button></form>
    <?php else: echo e($u["ten_vai_tro"]); endif; ?></td>
    <td><?= e($u["trang_thai"]) ?>
    <?php if ($khoa && $khac): ?>
        <form method="post" style="display:inline"><?= $token ?><input type="hidden" name="viec" value="khoa"><input type="hidden" name="id" value="<?= $u["ma_nguoi_dung"] ?>">
        <button class="btn btn-outline btn-sm"><?= $u["trang_thai"] === "KHOA" ? "Mở khóa" : "Khóa" ?></button></form>
    <?php endif; ?></td>
</tr>
<?php endforeach; ?>
</table></div>
<?php endif; ?>

<?php if ($xemQ):
    $sua = kiemTraQuyen("QUAN_LY_QUYEN");
    $co = [];
    foreach ($conn->query("SELECT * FROM vai_tro_quyen") as $r) { $co[$r["ma_vai_tro"] . "-" . $r["ma_quyen"]] = true; }
?>
<h2>Ma trận vai trò - quyền</h2>
<form method="post"><?= $token ?><input type="hidden" name="viec" value="quyen">
<div class="cuon"><table class="bang">
<tr><th>Quyền</th><?php foreach ($vaiTro as $v): ?><th><?= e($v["ten_vai_tro"]) ?></th><?php endforeach; ?></tr>
<?php foreach ($conn->query("SELECT * FROM quyen ORDER BY ma_quyen") as $q): ?>
<tr><td><?= e($q["ten_quyen"]) ?></td>
<?php foreach ($vaiTro as $v): $k = $v["ma_vai_tro"] . "-" . $q["ma_quyen"]; ?>
    <td><input type="checkbox" name="q[]" value="<?= $k ?>" <?= isset($co[$k]) ? "checked" : "" ?> <?= !$sua || $v["ten_vai_tro"] === "ADMIN" ? "disabled" : "" ?>></td>
<?php endforeach; ?></tr>
<?php endforeach; ?>
</table></div>
<?php if ($sua): ?><button class="btn btn-primary">Lưu phân quyền</button><?php endif; ?>
</form>
<?php endif; ?>

</div></main>
<?php include "includes/footer.php"; ?>
</body>
</html>
