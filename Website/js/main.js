// Cakely site: progressive enhancement only. The page is complete without this file.
(function () {
  'use strict';

  var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  function easeOutCubic(t) { return 1 - Math.pow(1 - t, 3); }
  function easeInOut(t) { return t < .5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2; }

  // Time-based tween. Uses rAF, with a timer fallback so it still finishes
  // when the browser throttles rAF (background or embedded views).
  function tween(duration, ease, onFrame, onDone) {
    var start = performance.now();
    var done = false;
    function tick() {
      if (done) return;
      var t = Math.min((performance.now() - start) / duration, 1);
      onFrame(ease(t));
      if (t >= 1) { done = true; if (onDone) onDone(); return; }
      schedule();
    }
    function schedule() {
      var fired = false;
      var run = function () { if (!fired) { fired = true; tick(); } };
      requestAnimationFrame(run);
      setTimeout(run, 50);
    }
    schedule();
  }

  // Sweep an SVG mask circle (pathLength=1) from empty to full, like a scan:
  // the dash grows from 0 to the full circumference.
  function sweep(circle, duration, onFrame, onDone) {
    if (!circle) { if (onDone) onDone(); return; }
    if (reduce) { circle.style.strokeDasharray = '1 2'; if (onFrame) onFrame(1); if (onDone) onDone(); return; }
    circle.style.strokeDasharray = '0 2';
    tween(duration, easeInOut, function (p) {
      circle.style.strokeDasharray = p + ' 2';
      if (onFrame) onFrame(p);
    }, onDone);
  }

  /* ---------- nav shadow ---------- */
  var nav = document.querySelector('.nav');
  if (nav) {
    var onScroll = function () { nav.classList.toggle('is-scrolled', window.scrollY > 8); };
    window.addEventListener('scroll', onScroll, { passive: true });
    onScroll();
  }

  /* ---------- hero: scan, then pull the slice out ---------- */
  var hero = document.querySelector('.hero-visual');
  if (hero) {
    var sweepCircle = hero.querySelector('#sb-sweep');
    var nameEl = hero.querySelector('[data-sb-name]');
    var sizeEl = hero.querySelector('[data-sb-size]');
    var stateEl = hero.querySelector('[data-scan-state]');
    var slice = hero.querySelector('.sb-slice');
    var tag = hero.querySelector('.slice-tag');
    var total = parseInt(sizeEl.textContent, 10) || 0;

    var showTotal = function () {
      hero.removeAttribute('data-scanning');
      nameEl.textContent = 'Macintosh HD';
      sizeEl.textContent = String(total);
    };

    hero.setAttribute('data-scanning', '');
    nameEl.textContent = 'Сканирую…';
    sizeEl.textContent = '0';
    if (stateEl) stateEl.textContent = 'Пример: сканирование диска.';

    setTimeout(function () {
      sweep(sweepCircle, 2000, function (p) {
        sizeEl.textContent = String(Math.round(total * easeOutCubic(p)));
      }, function () {
        showTotal();
        if (stateEl) stateEl.textContent = 'Пример диска.';
        setTimeout(function () {
          if (slice) slice.classList.add('is-out');
          if (tag) tag.classList.add('is-in');
        }, reduce ? 0 : 450);
      });
    }, reduce ? 0 : 350);
  }

  /* ---------- sunburst hover: show the hovered folder in the centre ---------- */
  document.querySelectorAll('.sb-wrap').forEach(function (wrap) {
    var rings = wrap.querySelector('.sb-rings');
    var nameEl = wrap.querySelector('[data-sb-name]');
    var sizeEl = wrap.querySelector('[data-sb-size]');
    if (!rings || !nameEl || !sizeEl) return;
    // Both demo charts show the same sample disk.
    var defName = 'Macintosh HD';
    var defSize = '372';
    var busy = function () { return !!wrap.closest('[data-scanning]'); };
    rings.addEventListener('mouseover', function (e) {
      if (busy()) return;
      var seg = e.target.closest('.sb-seg');
      if (!seg) return;
      nameEl.textContent = seg.getAttribute('data-name') + (seg.getAttribute('data-note') ? ', ' + seg.getAttribute('data-note') : '');
      sizeEl.textContent = seg.getAttribute('data-size');
    });
    rings.addEventListener('mouseleave', function () {
      if (busy()) return;
      nameEl.textContent = defName;
      sizeEl.textContent = defSize;
    });
  });

  /* ---------- scroll reveals ---------- */
  var revealTargets = document.querySelectorAll('.reveal, .get');
  if ('IntersectionObserver' in window) {
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (entry.isIntersecting) {
          entry.target.classList.add('is-in');
          io.unobserve(entry.target);
        }
      });
    }, { rootMargin: '0px 0px -12% 0px', threshold: 0.12 });
    revealTargets.forEach(function (el) { io.observe(el); });
  } else {
    revealTargets.forEach(function (el) { el.classList.add('is-in'); });
  }

  /* ---------- view switcher (blocks / circle) ---------- */
  var views = document.querySelector('[data-views]');
  if (views) {
    var buttons = views.querySelectorAll('.seg-btn');
    var thumb = views.querySelector('.seg-thumb');

    var placeThumb = function (btn) {
      if (!thumb || !btn) return;
      thumb.style.width = btn.offsetWidth + 'px';
      thumb.style.transform = 'translateX(' + (btn.offsetLeft - 4) + 'px)';
    };

    var select = function (btn, focus) {
      buttons.forEach(function (b) {
        var on = b === btn;
        b.classList.toggle('is-active', on);
        b.setAttribute('aria-selected', on ? 'true' : 'false');
        b.tabIndex = on ? 0 : -1;
        var pane = document.getElementById(b.getAttribute('aria-controls'));
        if (pane) pane.classList.toggle('is-active', on);
      });
      placeThumb(btn);
      if (focus) btn.focus();
      if (btn.getAttribute('data-view') === 'circle') {
        var pane = document.getElementById(btn.getAttribute('aria-controls'));
        sweep(pane && pane.querySelector('circle[pathLength]'), 900);
      }
    };

    buttons.forEach(function (btn, i) {
      btn.addEventListener('click', function () { select(btn, false); });
      btn.addEventListener('keydown', function (e) {
        if (e.key === 'ArrowRight' || e.key === 'ArrowLeft') {
          e.preventDefault();
          var next = buttons[(i + (e.key === 'ArrowRight' ? 1 : -1) + buttons.length) % buttons.length];
          select(next, true);
        }
      });
    });

    var active = views.querySelector('.seg-btn.is-active');
    placeThumb(active);
    window.addEventListener('resize', function () { placeThumb(views.querySelector('.seg-btn.is-active')); });
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(function () { placeThumb(views.querySelector('.seg-btn.is-active')); });
  }
})();


// ---------- Donation prompt after download ----------
// TODO: put the real donation page here (Boosty, Ko-fi, Buy Me a Coffee, GitHub Sponsors…).
const DONATE_URL = '#support';
(() => {
  const dialog = document.getElementById('donate');
  const link = document.getElementById('donate-link');
  if (!dialog || typeof dialog.showModal !== 'function') return;
  link.href = DONATE_URL;
  document.querySelectorAll('a[href="Cakely.dmg"]').forEach((a) => {
    // The download itself is not blocked: the dialog only opens next to it.
    a.addEventListener('click', () => setTimeout(() => dialog.showModal(), 400));
  });
  dialog.addEventListener('click', (e) => { if (e.target === dialog) dialog.close(); });
})();
