// Theme toggle (auto -> light -> dark) and active-section highlight in the nav.
(function () {
  var root = document.documentElement;
  var btn = document.querySelector('.theme-toggle');
  if (btn) {
    var labels = btn.dataset.labels.split('|');
    var modes = ['auto', 'light', 'dark'];
    var cur = function () { return root.dataset.theme || 'auto'; };
    var paint = function () { btn.textContent = labels[modes.indexOf(cur())]; };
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
  var links = {};
  document.querySelectorAll('.nav a[href^="#"]').forEach(function (a) { links[a.getAttribute('href').slice(1)] = a; });
  var io = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) {
      if (e.isIntersecting && links[e.target.id]) {
        Object.values(links).forEach(function (a) { a.classList.remove('active'); });
        links[e.target.id].classList.add('active');
      }
    });
  }, { rootMargin: '-40% 0px -55% 0px' });
  document.querySelectorAll('main section[id]').forEach(function (s) { io.observe(s); });
})();
