<?php
/**
 * Issue #118: bbs_old Flash Replacement, Menu Cache Regeneration & Broken Image Cleanup
 * Idempotent migration script for MySQL `hr` database and XE 1.1.1 cache under /var/www/html/bbs_old
 *
 * Usage:
 *   php migrate_bbs_old_db.php --dry-run
 *   php migrate_bbs_old_db.php --apply
 */

error_reporting(E_ALL & ~E_DEPRECATED & ~E_STRICT & ~E_NOTICE);
$dryRun = !in_array('--apply', $argv);

$bbsRoot = '/var/www/html/bbs_old';
if (!is_dir($bbsRoot)) {
    fwrite(STDERR, "Error: $bbsRoot not found (run inside hyanglin-home-src-web-1 container).\n");
    exit(1);
}

define('__ZBXE__', true);
define('__XE__', true);
include $bbsRoot . '/files/config/db.config.php';

$host = isset($db_info->db_hostname) ? $db_info->db_hostname : $db_info->master_db['db_hostname'];
$user = isset($db_info->db_userid) ? $db_info->db_userid : $db_info->master_db['db_userid'];
$pass = isset($db_info->db_password) ? $db_info->db_password : $db_info->master_db['db_password'];
$db   = isset($db_info->db_database) ? $db_info->db_database : $db_info->master_db['db_database'];

$pdo = new PDO("mysql:host=$host;dbname=$db;charset=latin1", $user, $pass);
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$pdo->exec("SET NAMES utf8");

echo "Mode: " . ($dryRun ? "DRY-RUN" : "APPLY") . " (DB=$db)\n";

/**
 * Helper: Build HTML title from textFlash query value "제목*HEX*크기"
 */
function buildFlashTitleHtml($paramStr) {
    $decoded = rawurldecode($paramStr);
    $parts = explode('*', $decoded);
    $title = isset($parts[0]) ? trim(str_replace('_', ' ', $parts[0])) : '';
    if ($title === '') {
        return '';
    }
    $hex = isset($parts[1]) ? preg_replace('/[^0-9A-Fa-f]/', '', $parts[1]) : '333333';
    if (strlen($hex) !== 3 && strlen($hex) !== 6) {
        $hex = '333333';
    }
    $scale = isset($parts[2]) ? intval($parts[2]) : 70;
    $fontSize = ($scale >= 75) ? '18px' : (($scale <= 60) ? '15px' : '17px');
    $safe = htmlspecialchars($title, ENT_QUOTES, 'UTF-8');
    return '<h3 class="hr-board-title" style="margin:0;padding:6px 0 4px 0;font-size:' . $fontSize .
        ';line-height:1.35;font-weight:bold;color:#' . $hex .
        ';font-family:\'맑은 고딕\',\'Malgun Gothic\',돋움,Dotum,굴림,Gulim,sans-serif;letter-spacing:-0.5px;">' .
        $safe . '</h3>';
}

/**
 * Transform board comment / header HTML:
 * 1) Replace flashshow('/flash/textFlash*.swf?t=...') and <embed src=/flash/textFlash*.swf?t=...>
 * 2) Remove broken /img/* <img> tags, broken movie popup lines, and broken url(/img/*) backgrounds
 * 3) Normalize excessive left margins left over from removed /img/{mid}.jpg backgrounds
 * 4) If empty after removing a broken banner image, insert $fallbackTitle
 */
function cleanBoardFragment($html, $fallbackTitle = '', $preserveWebzineBedaMargin = false) {
    $out = $html;

    // Remove empty spacer flash blocks like <div ...><script>flashshow('/flash/textFlash1.swf?t=*AA1A04*80'...)</script></div>
    $out = preg_replace_callback(
        '/<(div|span)[^>]*>\s*<script[^>]*>\s*flashshow\(\s*[\'"]\/flash\/textFlash\d*\.swf\?t=([^\'"]*)[\'"][^)]*\)\s*;?\s*<\/script>\s*<\/\1>/is',
        function ($m) {
            $titleHtml = buildFlashTitleHtml($m[2]);
            if ($titleHtml === '') {
                return '';
            }
            return '<div style="margin:4px 0 4px 20px;">' . $titleHtml . '</div>';
        },
        $out
    );

    // Remaining standalone flashshow('.../textFlash*.swf?t=...')
    $out = preg_replace_callback(
        '/<script[^>]*>\s*flashshow\(\s*[\'"]\/flash\/textFlash\d*\.swf\?t=([^\'"]*)[\'"][^)]*\)\s*;?\s*<\/script>/is',
        function ($m) {
            return buildFlashTitleHtml($m[1]);
        },
        $out
    );

    // <embed ... src=/flash/textFlash*.swf?t=...></embed>
    $out = preg_replace_callback(
        '/<embed[^>]*src=[\'"]?\/flash\/textFlash\d*\.swf\?t=([^\s\'">]+)[^>]*>(?:\s*<\/embed>)?/is',
        function ($m) {
            return buildFlashTitleHtml($m[1]);
        },
        $out
    );

    // Remove obsolete "별도창에서 동영상을 보시려면 <a href="javascript:viewMovie();"><img src=/img/new_win.gif></a> 을 클릭하십시요.<br>"
    $out = preg_replace('/별도창에서\s*동영상을\s*보시려면\s*<a[^>]*viewMovie[^>]*>.*?<\/a>\s*을\s*클릭하십시요\.?\s*(?:<br\s*\/?>)?/isu', '', $out);
    $out = preg_replace('/오디오를\s*듣는\s*중\s*멈춤\s*등을\s*하려면\s*오른쪽[^<]*<img[^>]*\/img\/player_[^>]*>.*?(?:<br\s*\/?>)/isu', '', $out);

    // Remove HTML comments containing broken /flash/ or /img/
    $out = preg_replace('/<!--[^>]*?(?:\/flash\/|\/img\/)[^>]*?-->/is', '', $out);

    // Remove <a><img src="/img/..."></a> broken banner links
    $out = preg_replace('/<a\b[^>]*>\s*<img\b[^>]*src=[\'"]?(?:https?:\/\/(?:www\.)?hyanglin\.org)?\/img\/[^\'">\s]+[\'"]?[^>]*>\s*<\/a>/is', '', $out);

    // Remove standalone <img src="/img/...">
    $out = preg_replace('/<img\b[^>]*src=[\'"]?(?:https?:\/\/(?:www\.)?hyanglin\.org)?\/img\/[^\'">\s]+[\'"]?[^>]*\/?>/is', '', $out);

    // Remove empty description divs that only contain <br> and whitespace
    $out = preg_replace('/<div\b[^>]*border-left[^>]*>(?:\s|<br\s*\/?>|&nbsp;)*<\/div>/is', '', $out);

    // Special case: webzine10_17, 18, 19 boxes that had height:167px; background-image:url(/img/...) + 7 <br/>s
    if (preg_match('/background(?:-image)?\s*:\s*[^;"]*url\(\s*[\'"]?\/img\//i', $out)) {
        $out = preg_replace('/background(?:-image)?\s*:\s*[^;"]*url\(\s*[\'"]?\/img\/[^)\'"]+[\'"]?\s*\)[^;"]*;?/i', 'background:#f9faf5;padding:10px 14px;border:1px solid #e2e8d5;', $out);
        $out = preg_replace('/height\s*:\s*167px\s*;?/i', 'height:auto;', $out);
        $out = preg_replace('/(?:<br\s*\/?>\s*){3,}/i', '', $out);
        if ($fallbackTitle !== '' && stripos($out, 'hr-board-title') === false) {
            $safe = htmlspecialchars($fallbackTitle, ENT_QUOTES, 'UTF-8');
            $out = '<div style="margin:4px 0 6px 10px;"><h3 class="hr-board-title" style="margin:0;font-size:17px;font-weight:bold;color:#385A1E;">' . $safe . '</h3></div>' . $out;
        }
    }

    // Adjust margin-left:120px (which was offset for deleted /img/{mid}.jpg) -> margin-left:20px
    if (!$preserveWebzineBedaMargin && stripos($out, 'webzine_beda.jpg') === false && stripos($out, '_hh4.jpg') === false) {
        $out = preg_replace('/margin-left\s*:\s*120px/i', 'margin-left:20px', $out);
    }

    // Clean empty wrapper divs left over after removing <img src=/img/...>
    $plain = trim(preg_replace('/(&nbsp;|\s)+/u', '', strip_tags($out, '<img><iframe><embed><object>')));
    if ($plain === '' && stripos($out, '<img') === false && stripos($out, '<iframe') === false) {
        if ($fallbackTitle !== '') {
            $safe = htmlspecialchars($fallbackTitle, ENT_QUOTES, 'UTF-8');
            return '<div style="margin:6px 0 8px 20px;padding-bottom:4px;border-bottom:2px solid #86a644;"><h3 class="hr-board-title" style="margin:0;font-size:17px;font-weight:bold;color:#2C5E1A;font-family:\'맑은 고딕\',\'Malgun Gothic\',돋움,Dotum,sans-serif;">' . $safe . '</h3></div>';
        }
        return '';
    }

    return $out;
}

$backup = array(
    'timestamp' => date('c'),
    'layouts' => array(),
    'modules' => array(),
);

// 1. Normalize xe_layouts index_url (427, 428, 861)
$layoutUpdates = 0;
foreach ($pdo->query("SELECT layout_srl, extra_vars FROM xe_layouts WHERE layout_srl IN (427, 428, 861)") as $row) {
    $ev = @unserialize($row['extra_vars']);
    if (is_object($ev) && isset($ev->index_url) && $ev->index_url !== 'https://www.hyanglin.org/bbs_old/') {
        $backup['layouts'][$row['layout_srl']] = $row['extra_vars'];
        $ev->index_url = 'https://www.hyanglin.org/bbs_old/';
        $newEv = serialize($ev);
        $layoutUpdates++;
        if (!$dryRun) {
            $st = $pdo->prepare("UPDATE xe_layouts SET extra_vars = ? WHERE layout_srl = ?");
            $st->execute(array($newEv, $row['layout_srl']));
        }
    }
}
echo "Layouts updated: $layoutUpdates\n";

// 2. Clean Page modules (content) + schedule header_text + Board skin_vars
$pageUpdates = 0;
$headerUpdates = 0;
$skinVarUpdates = 0;

$stmtAll = $pdo->query("SELECT module_srl, mid, module, browser_title, layout_srl, content, header_text, skin_vars FROM xe_modules");
foreach ($stmtAll as $m) {
    $srl = $m['module_srl'];
    $mid = $m['mid'];
    $title = $m['browser_title'];
    $newContent = $m['content'];
    $newHeader = $m['header_text'];
    $newSkinVars = $m['skin_vars'];
    $changed = false;

    // A) Page content cleanup
    if ($m['module'] === 'page' && !empty($newContent) && in_array((int)$m['layout_srl'], array(427, 428, 861), true)) {
        $c = $newContent;

        if ((int)$srl === 141 && $mid === 'home') {
            // Remove commented flash, broken top image, broken 3 bible banners, and broken widget background images
            $c = preg_replace('/<!--\s*SCRIPT[^>]*home_top\.swf[^>]*-->\s*/is', '', $c);
            $c = preg_replace('/<img\b[^>]*20150121_main_top\.jpg[^>]*\/?>\s*/is', '', $c);
            $c = preg_replace('/(?:<a\b[^>]*>\s*<img\b[^>]*_2018_bible_study_banner\d\.jpg[^>]*>\s*<\/a>\s*)+/is', '', $c);
            $c = preg_replace('/BACKGROUND-IMAGE:\s*url\(\/img\/main_small_beda0\d\.jpg\);?\s*/i', 'BACKGROUND-IMAGE: none; ', $c);
            $c = str_replace('widget_padding_left="55px"', 'widget_padding_left="6px"', $c);
        } elseif ((int)$srl === 364 && $mid === 'hr5') {
            // Remove broken flash map while keeping hr_map_imsi.jpg
            $c = preg_replace('/(?:<br\s*\/?>\s*)*<script[^>]*>\s*flashshow\([^)]*hr_map_work2\.swf[^)]*\)\s*;?\s*<\/script>/is', '', $c);
        } elseif ((int)$srl === 203838 && $mid === 'hr7') {
            $c = str_replace('http://www.rorobrain.com/', 'https://www.rorobrain.com/', $c);
        } else {
            // Remove widgetContent blocks whose decoded body is ONLY a broken /img/ image or dead external swf
            $c = preg_replace_callback(
                '/<img\b[^>]*widget="widgetContent"[^>]*body="([A-Za-z0-9+\/=]+)"[^>]*\/?>/is',
                function ($wm) use ($mid, $title) {
                    $fullTag = $wm[0];
                    $dec = base64_decode($wm[1]);
                    if ($dec === false) {
                        return $fullTag;
                    }
                    // Dead external quiz flash in mid=quiz
                    if (stripos($dec, 'toto_quiz.swf') !== false) {
                        $notice = '<div style="margin:15px 20px;padding:18px;border:1px solid #d5e2b0;background:#f7fae9;color:#4a5d32;text-align:center;font-size:12px;">Adobe Flash 지원 종료에 따라 성경 Plus 퀴즈 플래시 서비스가 종료되었습니다.</div>';
                        $newTag = preg_replace('/HEIGHT:\s*\d+px/i', 'HEIGHT: auto', $fullTag);
                        return str_replace('body="' . $wm[1] . '"', 'body="' . base64_encode($notice) . '"', $newTag);
                    }
                    $cleaned = cleanBoardFragment($dec, '', stripos($dec, 'webzine_beda.jpg') !== false);
                    $cleaned = str_replace('http://www.hyanglin.org/bbs/webzine07', '/bbs_old/webzine07', $cleaned);
                    $cleaned = str_replace('</EMBED>', '', $cleaned);
                    if ($cleaned === '') {
                        return '';
                    }
                    if ($cleaned !== $dec) {
                        return str_replace('body="' . $wm[1] . '"', 'body="' . base64_encode($cleaned) . '"', $fullTag);
                    }
                    return $fullTag;
                },
                $c
            );
            $c = preg_replace('/BACKGROUND-IMAGE:\s*url\(\/img\/[^)]+\);?\s*/i', 'BACKGROUND-IMAGE: none; ', $c);
        }

        if ($c !== $newContent) {
            $newContent = $c;
            $changed = true;
            $pageUpdates++;
        }
    }

    // B) header_text cleanup (e.g., schedule srl=210)
    if (!empty($newHeader) && (stripos($newHeader, 'flash') !== false || stripos($newHeader, '/img/') !== false)) {
        $h = cleanBoardFragment($newHeader, $title);
        if ($h !== $newHeader) {
            $newHeader = $h;
            $changed = true;
            $headerUpdates++;
        }
    }

    // C) skin_vars->comment cleanup (171 boards; handles both string $sv->comment and object $sv->comment->value)
    if (!empty($newSkinVars) && (stripos($newSkinVars, 'flash') !== false || stripos($newSkinVars, '.swf') !== false || stripos($newSkinVars, '/img/') !== false)) {
        $sv = @unserialize($newSkinVars);
        if (is_object($sv) && isset($sv->comment)) {
            if (is_string($sv->comment)) {
                $origComment = $sv->comment;
                $cleanedComment = cleanBoardFragment($origComment, $title);
                if ($cleanedComment !== $origComment) {
                    $sv->comment = $cleanedComment;
                    $newSkinVars = serialize($sv);
                    $changed = true;
                    $skinVarUpdates++;
                }
            } elseif (is_object($sv->comment) && isset($sv->comment->value) && is_string($sv->comment->value)) {
                $origComment = $sv->comment->value;
                $cleanedComment = cleanBoardFragment($origComment, $title);
                if ($cleanedComment !== $origComment) {
                    $sv->comment->value = $cleanedComment;
                    $newSkinVars = serialize($sv);
                    $changed = true;
                    $skinVarUpdates++;
                }
            }
        }
    }

    if ($changed) {
        $backup['modules'][$srl] = array(
            'mid' => $mid,
            'content' => $m['content'],
            'header_text' => $m['header_text'],
            'skin_vars' => $m['skin_vars'],
        );
        if (!$dryRun) {
            $up = $pdo->prepare("UPDATE xe_modules SET content = ?, header_text = ?, skin_vars = ? WHERE module_srl = ?");
            $up->execute(array($newContent, $newHeader, $newSkinVars, $srl));
        }
    }
}

echo "Page modules updated: $pageUpdates\n";
echo "Module header_text updated: $headerUpdates\n";
echo "Board skin_vars updated: $skinVarUpdates\n";

if (!$dryRun) {
    $backupPath = $bbsRoot . '/files/backup_issue118_' . date('Ymd_His') . '.json';
    file_put_contents($backupPath, json_encode($backup, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT));
    echo "Saved DB backup to: $backupPath\n";

    // 3. Regenerate XE Menu Cache (menu_srl = 77) with proper HTTP host context
    $_SERVER['HTTP_HOST'] = 'www.hyanglin.org';
    $_SERVER['REQUEST_URI'] = '/bbs_old/';
    $_SERVER['SCRIPT_NAME'] = '/bbs_old/index.php';
    chdir($bbsRoot);
    require_once $bbsRoot . '/config/config.inc.php';
    $oContext = &Context::getInstance();
    $oContext->init();
    $oMenuAdminController = &getAdminController('menu');
    $oMenuAdminController->makeXmlFile(77);

    $menuCacheFile = $bbsRoot . '/files/cache/menu/77.php';
    if (file_exists($menuCacheFile)) {
        echo "Generated menu cache: $menuCacheFile (" . filesize($menuCacheFile) . " bytes)\n";
    } else {
        fwrite(STDERR, "Warning: Menu cache $menuCacheFile was not created!\n");
        exit(2);
    }

    // 4. Clear stale template/layout/module/optimized caches
    $cacheDirs = array('layout', 'module_info', 'template_compiled', 'optimized');
    foreach ($cacheDirs as $cd) {
        $target = $bbsRoot . '/files/cache/' . $cd;
        if (is_dir($target)) {
            $it = new RecursiveIteratorIterator(
                new RecursiveDirectoryIterator($target, RecursiveDirectoryIterator::SKIP_DOTS),
                RecursiveIteratorIterator::CHILD_FIRST
            );
            foreach ($it as $file) {
                if ($file->isFile()) {
                    @unlink($file->getRealPath());
                } elseif ($file->isDir()) {
                    @rmdir($file->getRealPath());
                }
            }
            echo "Cleared cache dir: $target\n";
        }
    }
}
