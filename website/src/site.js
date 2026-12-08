// Mobile menu, reveal on scroll, and the scroll scenes (Lenis + GSAP ScrollTrigger,
// the same toolkit as lejacob.dev). No tracking. Without the libraries, or with
// Reduce Motion on, the page stays static and complete.
(() => {
  const root = document.documentElement;
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];

  const burger = $('.burger');
  const close = () => { document.body.classList.remove('nav-open'); burger?.setAttribute('aria-expanded', 'false'); };
  burger?.addEventListener('click', () => {
    const open = document.body.classList.toggle('nav-open');
    burger.setAttribute('aria-expanded', String(open));
  });
  $$('.mobile-nav a').forEach((a) => a.addEventListener('click', close));
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape') close(); });

  // Two switches, remembered on this device: dark mode (light by default) and the
  // pixel world (a side feature, off by default). Both are set before the first
  // paint by the inline script in <head>, so nothing flashes.
  const save = (k, v) => { try { if (v) localStorage.setItem(k, v); else localStorage.removeItem(k); } catch (e) { /* private mode */ } };
  const themeBtn = $('.theme-toggle');
  const worldBtn = $('.world-toggle');
  const sync = () => {
    themeBtn?.setAttribute('aria-pressed', String(root.dataset.theme === 'dark'));
    worldBtn?.setAttribute('aria-pressed', String(root.classList.contains('world-on')));
  };
  sync();
  themeBtn?.addEventListener('click', () => {
    const dark = root.dataset.theme !== 'dark';
    if (dark) root.dataset.theme = 'dark'; else delete root.dataset.theme;
    const meta = $('meta[name="theme-color"]');
    if (meta) meta.content = dark ? '#0c0b10' : '#ecebf1';
    save('aos-theme', dark ? 'dark' : null);
    sync();
  });
  worldBtn?.addEventListener('click', () => {
    const on = !root.classList.contains('world-on');
    root.classList.toggle('world-on', on);
    save('aos-world', on ? 'on' : null);
    sync();
    if (on) {
      window.AOSWorld?.start();
      if (window.AOS?.lenis) window.AOS.lenis.scrollTo(0, { duration: 0.8 }); else scrollTo({ top: 0, behavior: 'smooth' });
    }
    if (window.ScrollTrigger) requestAnimationFrame(() => window.ScrollTrigger.refresh());
  });

  // Reveal once: blocks fade up as they come in. Runs again for every page the
  // world swaps in (world-engine.js calls window.AOS.init()).
  let io = null;
  function reveal() {
    const items = $$('main .reveal');
    if (!('IntersectionObserver' in window) || root.classList.contains('still')) {
      items.forEach((el) => el.classList.add('in'));
      return;
    }
    if (io) io.disconnect();
    io = new IntersectionObserver((entries) => {
      entries.forEach((e) => { if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); } });
    }, { rootMargin: '0px 0px -6% 0px', threshold: 0.06 });
    items.forEach((el, i) => { el.style.transitionDelay = `${(i % 4) * 50}ms`; io.observe(el); });
  }
  reveal();
  window.AOS = {
    init() {
      reveal();
      if (setup.done) { window.ScrollTrigger.getAll().forEach((t) => t.kill()); scenes(); }
    },
  };

  if (!root.classList.contains('motion')) return;
  addEventListener('DOMContentLoaded', setup);
  if (document.readyState !== 'loading') setup();

  function setup() {
    if (setup.done) return;
    const { gsap, ScrollTrigger, Lenis } = window;
    if (!gsap || !ScrollTrigger) { root.classList.replace('motion', 'still'); return; }
    setup.done = true;
    gsap.registerPlugin(ScrollTrigger);
    // Smooth scrolling, kept in step with ScrollTrigger; in-page links glide.
    if (Lenis) {
      // Lenis only smooths the wheel; touch scrolling stays the phone's own (no lag, no fight with momentum).
      const lenis = new Lenis({ duration: 1.1, easing: (t) => 1 - Math.pow(1 - t, 4), smoothWheel: true, syncTouch: false, anchors: false });
      window.AOS.lenis = lenis;
      lenis.on('scroll', ScrollTrigger.update);
      gsap.ticker.add((t) => lenis.raf(t * 1000));
      gsap.ticker.lagSmoothing(0);
      // Open dialogs (the map) and the phone menu scroll by themselves, never the page behind them.
      new MutationObserver(() => {
        const busy = document.body.classList.contains('nav-open') || root.classList.contains('map-shown');
        if (busy) lenis.stop(); else lenis.start();
      }).observe(document.body, { attributes: true, attributeFilter: ['class'] });
      new MutationObserver(() => (root.classList.contains('map-shown') ? lenis.stop() : lenis.start()))
        .observe(root, { attributes: true, attributeFilter: ['class'] });
      rubberBand(lenis);
      document.addEventListener('click', (e) => {
        const a = e.target.closest('a[href^="#"]');
        const id = a && a.getAttribute('href');
        const el = id && id.length > 1 && $(id);
        if (!el) return;
        e.preventDefault();
        lenis.scrollTo(el, { offset: -80, duration: 1.4 });
      });
    }
    addEventListener('load', () => ScrollTrigger.refresh());
    if (document.fonts) document.fonts.ready.then(() => ScrollTrigger.refresh());
    scenes();
  }

  // Rubber band at the page's ends (owner, 2026-12-08). Lenis takes the wheel, so the browser's own bounce is gone;
  // this gives it back for wheel and trackpad: past the top or bottom the page follows with growing resistance
  // (Apple's rubber-band curve) and springs home, critically damped, once the wheel goes quiet. Touch keeps the
  // phone's own bounce. Only main and the footer move, so the fixed header stays put. Reduce Motion: none.
  function rubberBand(lenis) {
    if (matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    const parts = () => $$('body > main, body > .site-foot');
    let over = 0; // raw overscroll in px: > 0 pulled down past the top, < 0 pushed up past the bottom
    let shown = 0; let vel = 0; let quietAt = 0; let raf = 0;
    const band = (x) => { const d = innerHeight; const c = 0.55; return Math.sign(x) * (1 - 1 / ((Math.abs(x) * c) / d + 1)) * d; };
    const paint = () => {
      const t = Math.abs(shown) < 0.1 ? '' : `translate3d(0, ${shown.toFixed(2)}px, 0)`;
      parts().forEach((el) => { el.style.transform = t; });
    };
    let last = performance.now();
    const tick = (now) => {
      const dt = Math.min(0.032, (now - last) / 1000); last = now;
      if (now > quietAt) {
        // Spring home: response 0.4 s, damping ratio 1 (no overshoot); `over` follows so a new pull starts from here.
        const w = (2 * Math.PI) / 0.4;
        vel += (-w * w * shown - 2 * w * vel) * dt;
        shown += vel * dt;
        over = shown === 0 ? 0 : invert(shown);
      } else {
        shown = band(over); vel = 0;
      }
      paint();
      if (Math.abs(shown) < 0.1 && Math.abs(vel) < 1 && now > quietAt) { shown = 0; over = 0; vel = 0; paint(); raf = 0; return; }
      raf = requestAnimationFrame(tick);
    };
    const invert = (y) => { const d = innerHeight; const c = 0.55; const a = Math.min(Math.abs(y) / d, 0.999); return Math.sign(y) * (d / c) * (1 / (1 - a) - 1); };
    addEventListener('wheel', (e) => {
      if (e.ctrlKey || lenis.isStopped || Math.abs(e.deltaX) > Math.abs(e.deltaY)) return;
      if (e.target.closest && e.target.closest('[data-lenis-prevent]')) return;
      const dy = e.deltaMode === 1 ? e.deltaY * 16 : e.deltaY;
      const atTop = lenis.animatedScroll <= 0.5 && lenis.targetScroll <= 0.5;
      const atEnd = lenis.animatedScroll >= lenis.limit - 0.5 && lenis.targetScroll >= lenis.limit - 0.5;
      if (over !== 0 && !atTop && !atEnd) { quietAt = 0; return; } // scrolling away from the edge: just spring home
      if ((atTop && dy < 0) || (atEnd && dy > 0) || over !== 0) {
        over -= dy;
        if ((atTop && over < 0) || (atEnd && over > 0)) over = 0;
        quietAt = performance.now() + 90;
        if (!raf) { last = performance.now(); raf = requestAnimationFrame(tick); }
      }
    }, { passive: true });
  }

  function scenes() {
    const { gsap, ScrollTrigger } = window;
    const phone = () => innerWidth <= 820;

    // Split a sentence into words, keeping each word's own tone (white or dimmed).
    const words = (el) => {
      const walk = (node) => [...node.childNodes].forEach((n) => {
        if (n.nodeType === 3) {
          const frag = document.createDocumentFragment();
          n.textContent.split(/(\s+)/).forEach((t) => {
            if (!t) return;
            if (/^\s+$/.test(t)) { frag.append(t); return; }
            const w = document.createElement('span'); w.className = 'w'; w.textContent = t; frag.append(w);
          });
          n.replaceWith(frag);
        } else if (n.nodeType === 1 && !n.classList.contains('w')) walk(n);
      });
      walk(el);
      return $$('.w', el);
    };

    // Hero: the headline rises word by word; the phone tips up flat, then drifts as you scroll on.
    const hero = root.classList.contains('world-on') && document.body.classList.contains('has-world') ? null : $('.hero');
    if (hero) {
      const h1 = $('h1', hero);
      if (h1) {
        const w = words(h1);
        w.forEach((x) => { x.style.display = 'inline-block'; });
        gsap.from(w, { yPercent: 70, opacity: 0, duration: 1.1, stagger: 0.06, ease: 'expo.out', delay: 0.1 });
      }
      gsap.from($$('.kicker, .lede, .ctas, .hero-note', hero), { y: 24, opacity: 0, duration: 1, stagger: 0.08, ease: 'expo.out', delay: 0.35 });
      const ph = $('.stage .phone', hero);
      if (ph) {
        const st = $('.stage', hero);
        gsap.set(st, { perspective: 1400 });
        gsap.fromTo(ph, { rotateX: 38, y: 120, scale: 0.86, opacity: 0 }, { rotateX: 0, y: 0, scale: 1, opacity: 1, duration: 1.6, ease: 'expo.out', delay: 0.2 });
        // The drift moves the stage, not the phone: two tweens on one element's y made the scroll tween
        // start from the entrance's first frame (120 px down), so the phone dropped on the first scroll.
        gsap.fromTo(st, { y: 0, rotate: 0 }, { y: -80, rotate: phone() ? 0 : -3, ease: 'none', immediateRender: false, scrollTrigger: { trigger: hero, start: 'top top', end: 'bottom top', scrub: 1 } });
      }
    }

    // All the sports run by on their own (a CSS loop in site.css), never tied to the scroll.

    // Big sentences light up word by word as they pass.
    $$('.quote, main .band .say.l').forEach((el) => {
      if (el.closest('.aura')) return;
      const w = words(el);
      gsap.fromTo(w, { opacity: 0.18 }, { opacity: 1, stagger: 0.08, ease: 'none', scrollTrigger: { trigger: el, start: 'top 85%', end: 'bottom 45%', scrub: 1 } });
    });

    // Phones beside the text: parallax with a slight turn (transform only, so it stays on the compositor).
    $$('main .band .stage').forEach((st, i) => {
      const ph = $$('.phone', st);
      ph.forEach((p, j) => gsap.fromTo(p, { y: 90 + j * 50, rotate: (i % 2 ? 3 : -3) * (phone() ? 0.5 : 1) }, {
        y: -60 - j * 30, rotate: 0, ease: 'none',
        scrollTrigger: { trigger: st, start: 'top bottom', end: 'bottom top', scrub: 1 },
      }));
    });

    // The row of screens fans up one after another.
    $$('.shot-row').forEach((row) => {
      const figs = $$('figure', row);
      figs.forEach((f) => f.classList.add('in'));
      gsap.fromTo(figs, { y: (i) => 140 + i * 70, rotate: (i) => (i - (figs.length - 1) / 2) * 4 }, {
        y: 0, rotate: 0, ease: 'power2.out', stagger: 0.05,
        scrollTrigger: { trigger: row, start: 'top 95%', end: 'top 35%', scrub: 1 },
      });
    });

    // Numbers count up once.
    $$('.figures .num, .aura .num').forEach((el) => {
      const m = el.textContent.match(/^(\D*)([\d,]+)(\D*)$/);
      if (!m) return;
      const end = +m[2].replace(/,/g, '');
      if (!end) return;
      const o = { v: 0 };
      gsap.to(o, {
        v: end, duration: end > 100 ? 2 : 1.3, ease: 'power3.out',
        scrollTrigger: { trigger: el, start: 'top 88%' },
        onUpdate: () => { el.textContent = m[1] + Math.round(o.v).toLocaleString('en-US') + m[3]; },
      });
    });

    // Colour cards open up as they arrive.
    $$('.cta .aura, .band .aura').forEach((a) => {
      gsap.fromTo(a, { scale: 0.9, borderRadius: 48 }, { scale: 1, borderRadius: 32, ease: 'none', scrollTrigger: { trigger: a, start: 'top bottom', end: 'top 45%', scrub: 1 } });
    });

    ScrollTrigger.refresh();
  }
})();

// App recordings: load and play only while on screen, pause when scrolled away.
// Reduce Motion (or no IntersectionObserver): the poster frame stays as a still.
(() => {
  const videos = [...document.querySelectorAll('video.screen-video')];
  if (!videos.length || !('IntersectionObserver' in window)) return;
  const still = matchMedia('(prefers-reduced-motion: reduce)');
  const seen = new IntersectionObserver((entries) => {
    for (const { target: v, isIntersecting } of entries) {
      if (isIntersecting && !still.matches) {
        if (!v.src) { v.src = v.dataset.src; }
        v.play().catch(() => {});
      } else if (!v.paused) {
        v.pause();
      }
    }
  }, { rootMargin: '120px 0px', threshold: 0.2 });
  videos.forEach((v) => seen.observe(v));
  still.addEventListener('change', () => { if (still.matches) videos.forEach((v) => v.pause()); });
})();
