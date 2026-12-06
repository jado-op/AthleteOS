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
      const lenis = new Lenis({ duration: 1.15, easing: (t) => 1 - Math.pow(1 - t, 4), smoothWheel: true });
      window.AOS.lenis = lenis;
      lenis.on('scroll', ScrollTrigger.update);
      gsap.ticker.add((t) => lenis.raf(t * 1000));
      gsap.ticker.lagSmoothing(0);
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
    const hero = document.body.classList.contains('has-world') ? null : $('.hero');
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
        gsap.set($('.stage', hero), { perspective: 1400 });
        gsap.fromTo(ph, { rotateX: 38, y: 120, scale: 0.86, opacity: 0 }, { rotateX: 0, y: 0, scale: 1, opacity: 1, duration: 1.6, ease: 'expo.out', delay: 0.2 });
        gsap.to(ph, { y: -80, rotate: phone() ? 0 : -3, ease: 'none', scrollTrigger: { trigger: hero, start: 'top top', end: 'bottom top', scrub: 1 } });
      }
    }

    // All the sports, sliding with the scroll and leaning with its speed.
    const band = $('.sports-band');
    if (band) {
      const track = $('.sports-track', band);
      gsap.fromTo(track, { xPercent: 0 }, { xPercent: -40, ease: 'none', scrollTrigger: { trigger: band, start: 'top bottom', end: 'bottom top', scrub: 0.6 } });
      const skew = gsap.quickTo(track, 'skewX', { duration: 0.5, ease: 'power3' });
      ScrollTrigger.create({ trigger: band, start: 'top bottom', end: 'bottom top', onUpdate: (s) => skew(gsap.utils.clamp(-12, 12, s.getVelocity() / -300)) });
    }

    // Big sentences light up word by word as they pass.
    $$('.quote, main .band .say.l').forEach((el) => {
      if (el.closest('.aura')) return;
      const w = words(el);
      gsap.fromTo(w, { opacity: 0.18 }, { opacity: 1, stagger: 0.08, ease: 'none', scrollTrigger: { trigger: el, start: 'top 85%', end: 'bottom 45%', scrub: 1 } });
    });

    // Phones beside the text: parallax with a slight turn.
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
