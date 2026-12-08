// Cakely site: progressive enhancement only. The page is complete without this file.
(function () {
  'use strict';

  // Donation page. TODO: replace with the real link (Boosty, Ko-fi, GitHub Sponsors…).
  var DONATE_URL = '#support';

  var root = document.documentElement;
  root.classList.add('js');
  var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* ---------- reveal on scroll ---------- */
  var io = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) {
      if (e.isIntersecting) { e.target.classList.add('is-in'); io.unobserve(e.target); }
    });
  }, { rootMargin: '0px 0px -8% 0px', threshold: 0.12 });
  document.querySelectorAll('.reveal, .card').forEach(function (el) { io.observe(el); });

  /* ---------- nav hairline ---------- */
  var nav = document.querySelector('.lnav');
  /* ---------- hero device grows as you scroll into it ---------- */
  var device = document.querySelector('[data-scale]');
  var ticking = false;
  function onScroll() {
    if (ticking) return;
    ticking = true;
    requestAnimationFrame(function () {
      ticking = false;
      var y = window.scrollY;
      if (nav) nav.classList.toggle('is-scrolled', y > 8);
      if (device && !reduce) {
        var p = Math.min(Math.max(y / (window.innerHeight * 0.6), 0), 1);
        device.style.setProperty('--s', (0.86 + 0.14 * p).toFixed(4));
      }
    });
  }
  window.addEventListener('scroll', onScroll, { passive: true });
  onScroll();

  /* ---------- count-up on the first highlight card ---------- */
  var num = document.querySelector('[data-count]');
  if (num && !reduce) {
    var target = parseInt(num.getAttribute('data-count'), 10);
    num.textContent = '0';
    var started = false;
    new IntersectionObserver(function (entries, obs) {
      if (!entries[0].isIntersecting || started) return;
      started = true; obs.disconnect();
      var t0 = performance.now();
      (function step(now) {
        var t = Math.min((now - t0) / 1400, 1);
        num.textContent = String(Math.round(target * (1 - Math.pow(1 - t, 3))));
        if (t < 1) requestAnimationFrame(step);
      })(t0);
    }, { threshold: 0.5 }).observe(num);
  }

  /* ---------- highlights gallery: dots + paddles ---------- */
  var gallery = document.querySelector('[data-gallery]');
  if (gallery) {
    var cards = Array.prototype.slice.call(gallery.querySelectorAll('.card'));
    var dotsBox = document.querySelector('.dots');
    var paddles = document.querySelectorAll('.paddle');
    var dots = cards.map(function (card, i) {
      var b = document.createElement('button');
      b.setAttribute('role', 'tab');
      b.setAttribute('aria-label', 'Карточка ' + (i + 1));
      b.addEventListener('click', function () { go(i); });
      dotsBox.appendChild(b);
      return b;
    });
    var current = 0;
    function go(i) {
      i = Math.max(0, Math.min(cards.length - 1, i));
      var card = cards[i];
      var left = card.offsetLeft - (gallery.clientWidth - card.clientWidth) / 2;
      gallery.scrollTo({ left: left, behavior: reduce ? 'auto' : 'smooth' });
    }
    function sync() {
      var mid = gallery.scrollLeft + gallery.clientWidth / 2;
      var best = 0, bestD = Infinity;
      cards.forEach(function (c, i) {
        var d = Math.abs(c.offsetLeft + c.clientWidth / 2 - mid);
        if (d < bestD) { bestD = d; best = i; }
      });
      current = best;
      dots.forEach(function (d, i) { d.setAttribute('aria-selected', i === best ? 'true' : 'false'); });
      paddles[0].disabled = gallery.scrollLeft < 4;
      paddles[1].disabled = gallery.scrollLeft + gallery.clientWidth > gallery.scrollWidth - 4;
    }
    paddles.forEach(function (p) {
      p.addEventListener('click', function () { go(current + parseInt(p.getAttribute('data-dir'), 10)); });
    });
    gallery.addEventListener('scroll', function () { requestAnimationFrame(sync); }, { passive: true });
    window.addEventListener('resize', sync);
    sync();
  }

  /* ---------- blocks / pie switch ---------- */
  var sw = document.querySelector('.switch');
  if (sw) {
    var views = document.querySelectorAll('.views-stage .view');
    sw.querySelectorAll('button').forEach(function (b) {
      b.addEventListener('click', function () {
        var v = b.getAttribute('data-view');
        sw.setAttribute('data-on', v);
        sw.querySelectorAll('button').forEach(function (x) { x.setAttribute('aria-selected', x === b ? 'true' : 'false'); });
        views.forEach(function (img) { img.classList.toggle('is-on', img.getAttribute('data-view') === v); });
      });
    });
  }

  /* ---------- accent picker recolors the page gradient ---------- */
  var accents = document.querySelectorAll('[data-accent]');
  accents.forEach(function (b) {
    b.addEventListener('click', function () {
      root.style.setProperty('--accent', b.getAttribute('data-accent'));
      accents.forEach(function (x) { x.setAttribute('aria-checked', x === b ? 'true' : 'false'); });
    });
  });

  /* ---------- donation offer after a download starts ---------- */
  var dialog = document.getElementById('donate');
  var link = document.getElementById('donate-link');
  if (link) link.href = DONATE_URL;
  if (dialog && typeof dialog.showModal === 'function') {
    document.querySelectorAll('[data-download]').forEach(function (a) {
      a.addEventListener('click', function () {
        setTimeout(function () { if (!dialog.open) dialog.showModal(); }, 400);
      });
    });
    dialog.querySelector('[data-close]').addEventListener('click', function () { dialog.close(); });
    if (link) link.addEventListener('click', function () { dialog.close(); });
    dialog.addEventListener('click', function (e) { if (e.target === dialog) dialog.close(); });
  }
})();
