<?php
require_once 'includes/config.php';
require_once 'includes/auth.php';

if (!defined('BASE_URL')) {
    $protocol = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
    define('BASE_URL', $protocol . '://' . $_SERVER['HTTP_HOST'] . rtrim(dirname($_SERVER['SCRIPT_NAME']), '/\\') . '/');
}

// Load pharmacy branding for login page
$_loginName    = getSetting('pharmacy_name',     '✨️ Gabi12 Pharmacy');
$_loginLogo    = getSetting('pharmacy_logo_text', '✨️');
$_loginTagline = getSetting('pharmacy_tagline',  'Your Trusted Health Partner');
$_loginPhone   = getSetting('support_phone',     '+233242062231');

if (isLoggedIn()) {
    header('Location: pages/dashboard.php');
    exit();
}

$error = '';
$success = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = trim($_POST['username'] ?? '');
    $password = $_POST['password'] ?? '';
    if (empty($username) || empty($password)) {
        $error = 'Please enter both username and password.';
    } elseif (loginUser($username, $password)) {
        header('Location: pages/dashboard.php');
        exit();
    } else {
        $error = 'Invalid username or password. Please try again.';
    }
}

if (isset($_GET['msg']) && $_GET['msg'] === 'logged_out') {
    $success = 'You have been successfully logged out.';
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login — ✨️ Gabi12 Pharmacy</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body class="login-page">

<!-- Decorative circles -->
<div style="position:absolute;width:350px;height:350px;border-radius:50%;border:2px solid rgba(249,115,22,.08);top:-80px;left:-80px;pointer-events:none;"></div>
<div style="position:absolute;width:200px;height:200px;border-radius:50%;border:2px solid rgba(22,163,74,.1);bottom:60px;right:60px;pointer-events:none;"></div>

<div class="container">
    <div class="row justify-content-center">
        <div class="col-11 col-sm-8 col-md-6 col-lg-4">

            <!-- Login Card -->
            <div class="login-card fade-in-up">
                <div class="login-card-header">
                    <div class="login-logo"><?= htmlspecialchars($_loginLogo) ?></div>
                    <h1 class="login-title"><?= htmlspecialchars($_loginName) ?></h1>
                    <p class="login-sub"><i class="bi bi-shield-check me-1"></i><?= htmlspecialchars($_loginTagline) ?></p>
                </div>

                <div class="login-body">
                    <h5 class="fw-700 mb-1" style="color:var(--dark)">Welcome Back 👋</h5>
                    <p class="text-muted mb-4" style="font-size:.82rem">Sign in to your account to continue</p>

                    <?php if ($error): ?>
                    <div class="alert alert-danger d-flex align-items-center gap-2 mb-3" style="font-size:.83rem;border-radius:10px;">
                        <i class="bi bi-x-octagon-fill text-danger"></i> <?= htmlspecialchars($error) ?>
                    </div>
                    <?php endif; ?>
                    <?php if ($success): ?>
                    <div class="alert alert-success d-flex align-items-center gap-2 mb-3" style="font-size:.83rem;border-radius:10px;">
                        <i class="bi bi-check-circle-fill"></i> <?= htmlspecialchars($success) ?>
                    </div>
                    <?php endif; ?>

                    <form method="POST" autocomplete="off">
                        <div class="mb-3">
                            <label class="form-label"><i class="bi bi-person me-1 text-orange"></i>Username</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-person-fill"></i></span>
                                <input type="text" name="username" class="form-control" placeholder="Enter your username"
                                    value="<?= htmlspecialchars($_POST['username'] ?? '') ?>" required autofocus>
                            </div>
                        </div>
                        <div class="mb-4">
                            <label class="form-label"><i class="bi bi-lock me-1 text-orange"></i>Password</label>
                            <div class="input-group" style="position:relative;">
                                <span class="input-group-text"><i class="bi bi-lock-fill"></i></span>
                                <input type="password" name="password" id="passwordInput" class="form-control" placeholder="Enter your password" required>
                                <button type="button" class="btn btn-outline-secondary" id="togglePwd" style="border-radius:0 8px 8px 0;">
                                    <i class="bi bi-eye" id="toggleIcon"></i>
                                </button>
                            </div>
                        </div>

                        <button type="submit" class="btn btn-orange w-100 py-2 fw-600" style="font-size:.95rem;">
                            <i class="bi bi-box-arrow-in-right me-2"></i>Sign In
                        </button>
                    </form>

                    <div class="mt-4 p-3 rounded-3" style="background:var(--gray-light);font-size:.76rem;">
                        <div class="fw-700 mb-2 text-muted"><i class="bi bi-info-circle me-1"></i>Default Credentials</div>
                        <div class="d-flex justify-content-between"><span>Admin:</span><code>admin / password</code></div>
                        <div class="d-flex justify-content-between"><span>Pharmacist:</span><code>pharmacist1 / password</code></div>
                        <div class="d-flex justify-content-between"><span>Cashier:</span><code>cashier1 / password</code></div>
                    </div>
                </div>
            </div>

            <!-- Footer copyright -->
            <div class="text-center mt-4" style="color:rgba(255,255,255,.5);font-size:.75rem;">
                &copy; <?= date('Y') ?> <strong style="color:rgba(255,255,255,.8);"><?= htmlspecialchars($_loginName) ?></strong><br>
                All Rights Reserved &mdash; Version 1.0.0
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
document.getElementById('togglePwd').addEventListener('click', function () {
    const inp = document.getElementById('passwordInput');
    const ico = document.getElementById('toggleIcon');
    if (inp.type === 'password') { inp.type = 'text'; ico.className = 'bi bi-eye-slash'; }
    else { inp.type = 'password'; ico.className = 'bi bi-eye'; }
});
</script>
</body>
</html>
