/**
 * Legacy Flash Replacement & Navigation Enhancement for hyanglin.org/bbs_old
 * Issue #118: Replaces deprecated .swf embeds (menu, board titles, counter) with HTML/CSS
 */
(function () {
  function escapeHtml(str) {
    return String(str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  function decodeParam(raw) {
    if (!raw) return '';
    try {
      return decodeURIComponent(raw);
    } catch (e) {
      try {
        return unescape(raw);
      } catch (e2) {
        return raw;
      }
    }
  }

  window.flashshow = function (url, width, height) {
    if (!url) return;
    var s = String(url);

    // 1) Board / Page Title Flash: /flash/textFlash1.swf?t=제목*HEX*크기
    var m = s.match(/textFlash\d*\.swf\?t=([^&'"]*)/i);
    if (m) {
      var parts = decodeParam(m[1]).split('*');
      var title = (parts[0] || '').replace(/_/g, ' ').replace(/^\s+|\s+$/g, '');
      if (!title) return;
      var hex = (parts[1] || '333333').replace(/[^0-9a-fA-F]/g, '');
      if (hex.length !== 3 && hex.length !== 6) hex = '333333';
      var scale = parseInt(parts[2], 10) || 70;
      var fontSize = scale >= 75 ? '18px' : scale <= 60 ? '15px' : '17px';
      document.write(
        '<h3 class="hr-flash-title" style="margin:0;padding:6px 0 4px 0;font-size:' +
          fontSize +
          ';line-height:1.35;font-weight:bold;color:#' +
          hex +
          ';font-family:\'맑은 고딕\',\'Malgun Gothic\',돋움,Dotum,굴림,Gulim,sans-serif;letter-spacing:-0.5px;">' +
          escapeHtml(title) +
          '</h3>'
      );
      return;
    }

    // 2) Counter Flash fallback
    var cm = s.match(/counter\.swf\?n=([^&'"]*)/i);
    if (cm) {
      var nums = decodeParam(cm[1]).split(',');
      var today = nums[0] || '0';
      var yesterday = nums[1] || '0';
      var total = nums[2] || '0';
      document.write(
        '<div class="hr-counter-box">' +
          '<div class="hr-counter-row"><span>Total</span><strong>' + escapeHtml(total) + '</strong></div>' +
          '</div>'
      );
      return;
    }
    // Deprecated decorative/menu .swf files are intentionally suppressed
  };

  // Override XE displayMultimedia only when .swf is requested
  function patchDisplayMultimedia() {
    if (typeof window.displayMultimedia === 'function' && !window.displayMultimedia._hrPatched) {
      var orig = window.displayMultimedia;
      var wrapped = function (src, w, h, options) {
        if (src && /\.swf(\?|$)/i.test(String(src))) {
          window.flashshow(src, w, h);
          return;
        }
        return orig.apply(this, arguments);
      };
      wrapped._hrPatched = true;
      window.displayMultimedia = wrapped;
    }
  }

  patchDisplayMultimedia();

  function initLegacyNavigation() {
    patchDisplayMultimedia();

    // GNB dropdown keyboard/touch & hover support
    var gnb = document.getElementById('gnb');
    if (gnb) {
      var items = gnb.children;
      for (var i = 0; i < items.length; i++) {
        (function (li) {
          if (li.tagName !== 'LI') return;
          li.addEventListener('mouseenter', function () {
            li.classList.add('open');
          });
          li.addEventListener('mouseleave', function () {
            li.classList.remove('open');
          });
          var link = li.querySelector('a');
          var sub = li.querySelector('.gnb-dropdown');
          if (link && sub) {
            link.addEventListener('focus', function () {
              for (var j = 0; j < items.length; j++) {
                if (items[j] !== li && items[j].classList) items[j].classList.remove('open');
              }
              li.classList.add('open');
            });
          }
        })(items[i]);
      }
      document.addEventListener('click', function (e) {
        if (!gnb.contains(e.target)) {
          for (var k = 0; k < items.length; k++) {
            if (items[k].classList) items[k].classList.remove('open');
          }
        }
      });
    }

    // LNB 3rd-level accordion toggle support while keeping link navigation intact
    var lnb = document.getElementById('lnb');
    if (lnb) {
      var lnbItems = lnb.children;
      for (var m = 0; m < lnbItems.length; m++) {
        (function (li) {
          if (li.tagName !== 'LI') return;
          var subUl = li.querySelector('ul');
          var toggleBtn = li.querySelector('.lnb-toggle');
          if (subUl && toggleBtn) {
            toggleBtn.addEventListener('click', function (ev) {
              ev.preventDefault();
              ev.stopPropagation();
              if (li.classList.contains('open')) {
                li.classList.remove('open');
                toggleBtn.innerHTML = '+';
              } else {
                li.classList.add('open');
                toggleBtn.innerHTML = '−';
              }
            });
          }
        })(lnbItems[m]);
      }
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initLegacyNavigation);
  } else {
    initLegacyNavigation();
  }
})();
