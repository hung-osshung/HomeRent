<?php
require_once "config/kiem_tra_quyen.php";
require_once "includes/helpers.php";

$page_title = "Trang chủ";
include "includes/head.php";
?>
<body>
<?php include "includes/header.php"; ?>

<main id="noi-dung">
    <section class="section">
        <div class="container">
            <?php if (daDangNhap()): ?>
                <h1>Xin chào, <?php echo e($_SESSION["ho_ten"] ?? ""); ?></h1>
                <h2>Quyền hiện có của bạn</h2>
                <ul>
                <?php foreach ($conn->query("SELECT ten_quyen FROM quyen ORDER BY ma_quyen") as $q): ?>
                    <?php if (kiemTraQuyen($q["ten_quyen"])): ?><li><?php echo e($q["ten_quyen"]); ?></li><?php endif; ?>
                <?php endforeach; ?>
                </ul>
            <?php else: ?>
                <h1>HomeRent - Phân quyền</h1>
                <p>Vui lòng đăng nhập hoặc đăng ký.</p>
            <?php endif; ?>
        </div>
    </section>
</main>

<?php include "includes/footer.php"; ?>
</body>
</html>
