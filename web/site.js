// Theme selector (light / dark / auto), active-section pill, reveal-on-scroll, header shadow and back-to-top.
(function () {
  var root = document.documentElement;
  var themeBtns = document.querySelectorAll('[data-theme-set]');
  var paint = function () {
    var m = root.dataset.theme || 'auto';
    themeBtns.forEach(function (b) { b.setAttribute('aria-pressed', b.dataset.themeSet === m); });
  };
  themeBtns.forEach(function (b) {
    b.addEventListener('click', function () {
      var m = b.dataset.themeSet;
      try {
        if (m === 'auto') { delete root.dataset.theme; localStorage.removeItem('theme'); }
        else { root.dataset.theme = m; localStorage.setItem('theme', m); }
      } catch (e) {}
      paint();
    });
  });
  paint();

  var bar = document.querySelector('.links');
  var moreBtn = document.querySelector('.more-btn');
  var setMenu = function (open) {
    bar.classList.toggle('open', open);
    document.body.classList.toggle('menu-open', open);
    moreBtn.setAttribute('aria-expanded', open);
  };
  if (moreBtn) {
    moreBtn.addEventListener('click', function () { setMenu(!bar.classList.contains('open')); });
    document.querySelector('.scrim').addEventListener('click', function () { setMenu(false); });
    bar.addEventListener('click', function (e) { if (e.target.closest('a')) setMenu(false); });
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') setMenu(false); });
  }

  var links = {};
  document.querySelectorAll('.links a[href^="#"]').forEach(function (a) { links[a.getAttribute('href').slice(1)] = a; });
  var spy = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) {
      if (e.isIntersecting && links[e.target.id]) {
        Object.values(links).forEach(function (a) { a.classList.remove('active'); a.removeAttribute('aria-current'); });
        var cur = links[e.target.id];
        cur.classList.add('active');
        cur.setAttribute('aria-current', 'true');
        if (moreBtn) moreBtn.classList.toggle('active', cur.classList.contains('more'));
        if (bar.scrollWidth > bar.clientWidth) bar.scrollTo({ left: cur.offsetLeft - (bar.clientWidth - cur.offsetWidth) / 2, behavior: 'smooth' });
      }
    });
  }, { rootMargin: '-40% 0px -55% 0px' });
  document.querySelectorAll('main section[id]').forEach(function (s) { spy.observe(s); });

  var reveal = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) {
      if (e.isIntersecting) { e.target.classList.add('in'); reveal.unobserve(e.target); }
    });
  }, { threshold: 0.12 });
  document.querySelectorAll('.reveal').forEach(function (el) {
    var i = Array.prototype.indexOf.call(el.parentNode.children, el);
    el.style.setProperty('--n', Math.min(i, 5));
    reveal.observe(el);
  });

  var nav = document.querySelector('.nav');
  var top = document.querySelector('.to-top');
  var onScroll = function () {
    var y = window.scrollY;
    if (nav) nav.classList.toggle('scrolled', y > 8);
    if (top) top.classList.toggle('show', y > 600);
  };
  window.addEventListener('scroll', onScroll, { passive: true });
  onScroll();
  if (top) top.addEventListener('click', function () { window.scrollTo({ top: 0, behavior: 'smooth' }); });
})();
