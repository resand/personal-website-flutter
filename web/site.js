// Theme toggle (auto -> light -> dark), active-section pill, reveal-on-scroll, header shadow and back-to-top.
(function () {
  var root = document.documentElement;
  var btn = document.querySelector('.theme-toggle');
  if (btn) {
    var labels = btn.dataset.labels.split('|');
    var modes = ['auto', 'light', 'dark'];
    var cur = function () { return root.dataset.theme || 'auto'; };
    var paint = function () {
      var m = cur();
      btn.dataset.mode = m;
      var l = labels[modes.indexOf(m)];
      btn.title = btn.title.split(' · ')[0] + ' · ' + l;
    };
    paint();
    btn.addEventListener('click', function () {
      var next = modes[(modes.indexOf(cur()) + 1) % 3];
      try {
        if (next === 'auto') { delete root.dataset.theme; localStorage.removeItem('theme'); }
        else { root.dataset.theme = next; localStorage.setItem('theme', next); }
      } catch (e) {}
      paint();
    });
  }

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
        Object.values(links).forEach(function (a) { a.classList.remove('active'); });
        var cur = links[e.target.id];
        cur.classList.add('active');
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
