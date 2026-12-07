// The world: every page is a place in a pixel-art sports building.
//
// A WebGL picture with a depth map (website/art/world.py) gives each place real
// depth: near things move more than far ones as the pointer or the page moves.
// The doors in a picture (.spot links) are real links; with motion allowed the
// camera flies into the clicked door, the next place morphs in and its page
// swaps in without a reload (history works, every URL is a real page).
// Small pixel animations run at 8 frames a second, like hand-made sprites.
// Reduce Motion, no WebGL or no JavaScript: the still picture and plain links.
(() => {
  const DATA = window.AOS_WORLD;
  const root = document.documentElement;
  const still = !root.classList.contains('motion');
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const SW = 252, SH = 168, RATIO = SW / SH;
  const norm = (p) => (p.endsWith('/') || p.endsWith('.html') ? p : `${p}/`);

  // ---------------------------------------------------------------- map
  const map = $('#map');
  const openMap = () => { if (map && !map.open) { map.showModal(); root.classList.add('map-shown'); } };
  const closeMap = () => { if (map && map.open) { map.close(); } };
  document.addEventListener('click', (e) => {
    if (e.target.closest('.map-open')) { e.preventDefault(); openMap(); }
    else if (e.target.closest('.map-close')) closeMap();
    else if (map && e.target === map) closeMap();   // click on the backdrop
  });
  if (map) map.addEventListener('close', () => root.classList.remove('map-shown'));

  // ---------------------------------------------------------------- spots: label follows the pointer
  function wireSpots(scope) {
    $$('.spot', scope).forEach((s) => {
      s.addEventListener('pointermove', (e) => {
        const r = s.getBoundingClientRect();
        s.style.setProperty('--lx', `${e.clientX - r.left}px`);
        s.style.setProperty('--ly', `${e.clientY - r.top}px`);
      });
      s.addEventListener('pointerenter', () => { s.classList.add('pointer'); hover(s); });
      s.addEventListener('pointerleave', () => { s.classList.remove('pointer'); hover(null); });
      s.addEventListener('focus', () => hover(s));
      s.addEventListener('blur', () => hover(null));
    });
  }
  let hoverRect = null, hoverAmt = 0;
  function hover(s) {
    hoverRect = s ? spotRect(s) : null;
    if (s) prefetch(s.href);
  }
  const spotRect = (s) => {
    const st = s.style;
    const x = parseFloat(st.getPropertyValue('--x')) / 100, y = parseFloat(st.getPropertyValue('--y')) / 100;
    const w = parseFloat(st.getPropertyValue('--w')) / 100, h = parseFloat(st.getPropertyValue('--h')) / 100;
    return [x, y, x + w, y + h];
  };

  const world = $('.world');
  wireSpots(document);

  // Door tags never sit under the page's words: a tag that would overlap the
  // headline, the text or another tag moves up until it is clear.
  function placeTags() {
    const tags = $$('.world-spots .spot-label');
    tags.forEach((t) => { t.style.setProperty('--dy', '0px'); t.style.setProperty('--dx', '0px'); });
    const hero = $('main > section:first-child');
    const pad = 8, W = document.documentElement.clientWidth, H = innerHeight;
    const head = $('.site-head');
    const minTop = (head ? head.getBoundingClientRect().bottom : 0) + pad;
    const blocks = [...(hero ? $$('.say, h1, h2, p, .kicker, .ctas, .btn', hero) : []), ...$$('.world-hint, .edge')]
      .map((e) => e.getBoundingClientRect()).filter((r) => r.width && r.height);
    const hit = (a, b) => a.left < b.right + pad && a.right > b.left - pad && a.top < b.bottom + pad && a.bottom > b.top - pad;
    const placed = [];
    // Each tag takes the nearest free spot to its place: on screen, below the
    // header, clear of the words and of the other tags.
    const steps = [0];
    for (let k = 6; k < Math.max(W, H); k += 6) steps.push(-k, k);
    tags.map((t) => [t, t.getBoundingClientRect()]).sort((a, b) => a[1].top - b[1].top).forEach(([t, r]) => {
      const w = r.right - r.left, h = r.bottom - r.top;
      let best = null;
      for (const dy of steps) {
        if (best && Math.abs(dy) >= best.cost) break;
        const top = r.top + dy;
        if (top < minTop || top + h > H - pad) continue;
        for (const dx of steps) {
          const cost = Math.abs(dy) + Math.abs(dx) * 1.4;
          if (best && cost >= best.cost) break;
          const left = r.left + dx;
          if (left < 12 || left + w > W - 12) continue;
          const box = { left, right: left + w, top, bottom: top + h };
          if (!blocks.some((o) => hit(box, o)) && !placed.some((o) => hit(box, o))) { best = { dx, dy, cost, box }; break; }
        }
      }
      if (!best) { const top = Math.max(r.top, minTop); best = { dx: 0, dy: top - r.top, box: { left: r.left, right: r.right, top, bottom: top + h } }; }
      t.style.setProperty('--dx', `${Math.round(best.dx)}px`);
      t.style.setProperty('--dy', `${Math.round(best.dy)}px`);
      placed.push(best.box);
    });
  }
  window.AOS_placeTags = placeTags;
  addEventListener('resize', placeTags);
  addEventListener('load', placeTags);
  if (document.fonts) document.fonts.ready.then(placeTags);
  requestAnimationFrame(placeTags);

  // The world is a side feature: it starts only when the visitor switches it on
  // (the header's pixel button, remembered on this device). Until then nothing of
  // it loads: no picture, no WebGL.
  let started = false;
  window.AOSWorld = { start };
  if (root.classList.contains('world-on')) start();

  function start() {
    if (started) return;
    started = true;
    $$('.world-still[data-src]').forEach((i) => { i.src = i.dataset.src; delete i.dataset.src; });
    // First visit: say once how to get around.
    if (world && $('.spot', world)) {
      let seen = false;
      try { seen = localStorage.getItem('aos-world-hint') === '1'; } catch (e) { seen = true; }
      if (!seen) {
        const hint = document.createElement('p');
        hint.className = 'world-hint';
        hint.textContent = matchMedia('(hover: none)').matches ? 'Tap a marked place to walk there' : 'Click a marked place to walk there';
        world.append(hint);
        const gone = () => { hint.classList.add('gone'); try { localStorage.setItem('aos-world-hint', '1'); } catch (e) { /* private mode */ } };
        setTimeout(gone, 9000);
        document.addEventListener('click', (e) => { if (e.target.closest('.spot, .edge, .map-place')) gone(); });
      }
    }
    if (!world || still || !DATA) return;

    // ---------------------------------------------------------------- WebGL
    const canvas = document.createElement('canvas');
    canvas.className = 'world-gl';
    const gl = canvas.getContext('webgl', { antialias: false, alpha: false, premultipliedAlpha: false, preserveDrawingBuffer: false });
    if (!gl) return;
    world.prepend(canvas);

    const VS = 'attribute vec2 p;void main(){gl_Position=vec4(p,0.,1.);}';
    const FS = `precision highp float;
  uniform sampler2D c0,d0,c1,d1;
  uniform vec2 res;
  uniform vec4 m0,m1;      // frame per scene: x, y, w, h in canvas pixels
  uniform vec2 par;        // pointer / scroll parallax
  uniform vec2 k0,k1;      // camera travel centre per scene (scene uv)
  uniform float z0,z1;     // camera travel per scene (+ forward, - back)
  uniform float mixv;      // 0 = scene 0, 1 = scene 1
  uniform vec4 hr;         // hovered door (scene 0 uv)
  uniform float ha;        // hover amount
  vec2 look(sampler2D D,vec2 uv,vec2 k,float z){
    vec2 p=uv; float d=texture2D(D,uv).r;
    for(int i=0;i<5;i++){
      float s=1.+z*(.25+1.35*d);
      p=k+(uv-k)/s - par*(d-.42);
      d=texture2D(D,clamp(p,0.,1.)).r;
    }
    return p;
  }
  vec3 scene(sampler2D C,sampler2D D,vec4 m,vec2 k,float z,bool lit){
    vec2 f=vec2(gl_FragCoord.x,res.y-gl_FragCoord.y);
    vec2 uv=(f-m.xy)/m.zw;
    vec2 p=look(D,uv,k,z);
    vec3 col=texture2D(C,clamp(p,.001,.999)).rgb;
    if(lit&&ha>0.){
      bool inside=p.x>hr.x&&p.x<hr.z&&p.y>hr.y&&p.y<hr.w;
      col=inside?col*(1.+.14*ha):mix(col,col*vec3(.62,.62,.74),.55*ha);
    }
    return col;
  }
  void main(){
    vec3 a=mixv<1.?scene(c0,d0,m0,k0,z0,true):vec3(0.);
    vec3 b=mixv>0.?scene(c1,d1,m1,k1,z1,false):vec3(0.);
    gl_FragColor=vec4(mix(a,b,mixv),1.);
  }`;
    const sh = (type, src) => { const s = gl.createShader(type); gl.shaderSource(s, src); gl.compileShader(s); return s; };
    const prog = gl.createProgram();
    gl.attachShader(prog, sh(gl.VERTEX_SHADER, VS));
    gl.attachShader(prog, sh(gl.FRAGMENT_SHADER, FS));
    gl.linkProgram(prog);
    if (!gl.getProgramParameter(prog, gl.LINK_STATUS)) { canvas.remove(); return; }
    gl.useProgram(prog);
    const buf = gl.createBuffer();
    gl.bindBuffer(gl.ARRAY_BUFFER, buf);
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
    const loc = gl.getAttribLocation(prog, 'p');
    gl.enableVertexAttribArray(loc);
    gl.vertexAttribPointer(loc, 2, gl.FLOAT, false, 0, 0);
    const U = {};
    ['c0', 'd0', 'c1', 'd1', 'res', 'm0', 'm1', 'par', 'k0', 'k1', 'z0', 'z1', 'mixv', 'hr', 'ha'].forEach((n) => { U[n] = gl.getUniformLocation(prog, n); });
    [['c0', 0], ['d0', 1], ['c1', 2], ['d1', 3]].forEach(([n, i]) => gl.uniform1i(U[n], i));

    const texture = (unit, src, nearest) => {
      const t = gl.createTexture();
      gl.activeTexture(gl.TEXTURE0 + unit);
      gl.bindTexture(gl.TEXTURE_2D, t);
      const f = nearest ? gl.NEAREST : gl.LINEAR;
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, f);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, f);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, src);
      return t;
    };
    const bindTo = (unit, t) => { gl.activeTexture(gl.TEXTURE0 + unit); gl.bindTexture(gl.TEXTURE_2D, t); };

    // ---------------------------------------------------------------- scenes (picture + depth + sprite effects)
    const img = (src) => new Promise((ok, no) => { const i = new Image(); i.onload = () => ok(i); i.onerror = no; i.src = src; });
    const cache = new Map();
    function loadScene(id) {
      if (!cache.has(id)) {
        cache.set(id, Promise.all([img(`/assets/world/${id}.png`), img(`/assets/world/${id}-d.png`)]).then(([pic, dep]) => {
          const cv = document.createElement('canvas');
          cv.width = SW; cv.height = SH;
          const cx = cv.getContext('2d');
          cx.drawImage(pic, 0, 0);
          return { id, pic, dep, cv, cx, fx: makeFx(id, cx), color: null, depth: null };
        }));
      }
      return cache.get(id);
    }
    function upload(s, unitC, unitD) {
      if (!s.color) { s.color = texture(unitC, s.cv, true); s.depth = texture(unitD, s.dep, false); }
      bindTo(unitC, s.color); bindTo(unitD, s.depth);
    }

    // Sprite effects, drawn into the scene's own 252 x 168 canvas.
    function makeFx(id, cx) {
      const base = cx.getImageData(0, 0, SW, SH);
      const px = base.data;
      const L = (x, y) => { const i = (y * SW + x) * 4; return px[i] * 0.3 + px[i + 1] * 0.59 + px[i + 2] * 0.11; };
      // twinkle: small bright lights well above their surroundings
      const lights = [];
      for (let y = 1; y < SH - 1; y++) {
        for (let x = 1; x < SW - 1; x++) {
          const l = L(x, y);
          if (l < 175) continue;
          const ring = (L(x - 1, y) + L(x + 1, y) + L(x, y - 1) + L(x, y + 1)) / 4;
          if (l - ring > 45) lights.push([x, y]);
        }
      }
      let seed = id.length * 7919;
      const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
      const tw = lights.sort(() => rnd() - 0.5).slice(0, 36).map(([x, y]) => ({ x, y, off: 0 }));
      const conf = (DATA.fx || {})[id] || {};
      // water glints: the bright pixels of a water or ice area
      const glints = [];
      if (conf.water) {
        const [wx, wy, ww, wh] = conf.water;
        for (let y = wy; y < Math.min(SH - 1, wy + wh); y++) {
          for (let x = Math.max(1, wx); x < Math.min(SW - 1, wx + ww); x++) {
            const l = L(x, y), ring = (L(x - 1, y) + L(x + 1, y)) / 2;
            if (l - ring > 14) glints.push([x, y]);
          }
        }
      }
      const motes = conf.motes ? Array.from({ length: 24 }, () => ({ x: 0, y: 0, v: 0.15 + rnd() * 0.3, p: rnd() * 6, live: false })) : [];
      const inPoly = (poly, x, y) => {
        let inside = false;
        for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) {
          const [xi, yi] = poly[i], [xj, yj] = poly[j];
          if ((yi > y) !== (yj > y) && x < ((xj - xi) * (y - yi)) / (yj - yi) + xi) inside = !inside;
        }
        return inside;
      };
      let step = 0, flick = 0;
      return function tick() {
        step++;
        cx.putImageData(base, 0, 0);
        const frame = cx.getImageData(0, 0, SW, SH), d = frame.data;
        const set = (x, y, k) => { const i = (y * SW + x) * 4; d[i] *= k; d[i + 1] *= k; d[i + 2] *= k; };
        for (const t of tw) {
          if (t.off > 0) { t.off--; set(t.x, t.y, 0.55); } else if (rnd() < 0.025) t.off = 2;
        }
        for (const [x, y] of glints) {
          const phase = (x * 3 + y * 5 + step) % 11;
          if (phase < 2) set(x, y, 1.25); else if (phase > 8) set(x, y, 0.8);
        }
        if (conf.flicker) {
          if (flick > 0) flick--; else if (rnd() < 0.012) flick = 3;
          if (flick >= 2) { const [fx0, fy0, fw, fh] = conf.flicker; for (let y = fy0; y < fy0 + fh; y++) for (let x = fx0; x < fx0 + fw; x++) set(x, y, 0.45); }
        }
        cx.putImageData(frame, 0, 0);
        if (motes.length) {
          const ys = conf.motes.map((q) => q[1]), xs = conf.motes.map((q) => q[0]);
          const x0 = Math.min(...xs), x1 = Math.max(...xs), y0 = Math.min(...ys), y1 = Math.max(...ys);
          for (const m of motes) {
            if (!m.live || !inPoly(conf.motes, Math.round(m.x), Math.round(m.y))) {
              m.x = x0 + rnd() * (x1 - x0); m.y = y0 + rnd() * (y1 - y0); m.live = true;
            }
            m.x += m.v * 0.5; m.y -= m.v * 0.3 + Math.sin(step / 9 + m.p) * 0.12;
            const ix = Math.round(m.x), iy = Math.round(m.y);
            if (inPoly(conf.motes, ix, iy) && Math.sin(step / 5 + m.p * 3) > -0.3) {
              cx.fillStyle = m.p > 3 ? 'rgba(255,227,184,.9)' : 'rgba(255,196,138,.8)';
              cx.fillRect(ix, iy, 1, 1);
            }
          }
        }
      };
    }

    // ---------------------------------------------------------------- layout: the picture covers the stage
    let cw = 0, ch = 0, dpr = 1;
    const frameFor = (fx) => {
      const fw = Math.max(cw, ch * RATIO * 1.06), fh = fw / RATIO;   // 6 % spare for the parallax
      return [(cw - fw) * fx, (ch - fh) * 0.5, fw, fh];
    };
    function resize() {
      const r = world.getBoundingClientRect();
      dpr = Math.min(2, devicePixelRatio || 1);
      cw = r.width; ch = r.height;
      canvas.width = Math.round(cw * dpr); canvas.height = Math.round(ch * dpr);
      gl.viewport(0, 0, canvas.width, canvas.height);
      placeFrame();
      dirty = true;
    }
    function placeFrame() {
      const [x, y, w, h] = frameFor(cur.fx);
      const f = $('.world-frame', world);
      if (f) Object.assign(f.style, { left: `${x}px`, top: `${y}px`, width: `${w}px`, height: `${h}px` });
      placeTags();
    }

    // ---------------------------------------------------------------- state
    const here = DATA.places[norm(location.pathname)] || { scene: world.dataset.scene, fx: +getComputedStyle(world).getPropertyValue('--fx') || 0.5 };
    let cur = { scene: null, fx: here.fx };
    let next = null;                 // the arriving scene during a flight
    const cam = { z0: 0, z1: 0, k0: [0.5, 0.5], k1: [0.5, 0.5], mix: 0 };
    let px = 0, py = 0, tx = 0, ty = 0, scrollK = 0, dirty = true, visible = true;

    addEventListener('pointermove', (e) => {
      if (e.pointerType === 'touch') return;
      tx = (e.clientX / innerWidth - 0.5) * 2; ty = (e.clientY / innerHeight - 0.5) * 2;
    }, { passive: true });
    addEventListener('scroll', () => { scrollK = Math.min(1, scrollY / Math.max(1, ch)); dirty = true; }, { passive: true });
    addEventListener('resize', resize);
    new IntersectionObserver(([e]) => { visible = e.isIntersecting; }).observe(world);

    loadScene(here.scene).then((s) => {
      cur.scene = s;
      upload(s, 0, 1);
      world.classList.add('gl-on');
      resize();
      // arrive: a short dolly-in the first time the page opens
      fly({ from: 0.7, to: 0, ms: 1100, onFrame: (v) => { cam.z0 = -0.18 * v; } });
    });

    // 8 frames a second for the sprites
    setInterval(() => {
      if (!visible || !cur.scene) return;
      cur.scene.fx(); gl.activeTexture(gl.TEXTURE0); gl.bindTexture(gl.TEXTURE_2D, cur.scene.color);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, cur.scene.cv);
      dirty = true;
    }, 125);

    function draw() {
      requestAnimationFrame(draw);
      if (!cur.scene || !visible) return;
      const ox = px, oy = py;
      px += (tx - px) * 0.07; py += (ty - py) * 0.07;
      const ha = hoverAmt;
      hoverAmt += ((hoverRect && !flying ? 1 : 0) - hoverAmt) * 0.18;
      if (!dirty && Math.abs(ox - px) < 1e-4 && Math.abs(oy - py) < 1e-4 && Math.abs(ha - hoverAmt) < 1e-3 && !flying) return;
      dirty = false;
      gl.uniform2f(U.res, canvas.width, canvas.height);
      const f0 = frameFor(cur.fx).map((v) => v * dpr);
      gl.uniform4f(U.m0, ...f0);
      const f1 = next ? frameFor(next.fx).map((v) => v * dpr) : f0;
      gl.uniform4f(U.m1, ...f1);
      gl.uniform2f(U.par, px * 0.014, py * 0.01 - scrollK * 0.03);
      gl.uniform2f(U.k0, ...cam.k0); gl.uniform2f(U.k1, ...cam.k1);
      gl.uniform1f(U.z0, cam.z0); gl.uniform1f(U.z1, cam.z1);
      gl.uniform1f(U.mixv, cam.mix);
      gl.uniform4f(U.hr, ...(hoverRect || [0, 0, 0, 0]));
      gl.uniform1f(U.ha, hoverAmt);
      gl.drawArrays(gl.TRIANGLES, 0, 3);
    }
    requestAnimationFrame(draw);

    // ---------------------------------------------------------------- tweening
    let flying = false;
    const easeIn = (t) => t * t * t;
    const easeOut = (t) => 1 - Math.pow(1 - t, 4);
    const easeInOut = (t) => (t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2);
    function fly({ ms, onFrame, ease = easeOut, from = 1, to = 0 }) {
      return new Promise((done) => {
        const t0 = performance.now();
        flying = true;
        const stepFn = (now) => {
          const t = Math.min(1, (now - t0) / ms);
          onFrame(from + (to - from) * ease(t), t);
          dirty = true;
          if (t < 1) requestAnimationFrame(stepFn); else { flying = false; done(); }
        };
        requestAnimationFrame(stepFn);
      });
    }

    // ---------------------------------------------------------------- page swaps
    const pages = new Map();
    function prefetch(href) {
      const u = new URL(href, location.href);
      if (u.origin !== location.origin || !DATA.places[norm(u.pathname)]) return null;
      const key = norm(u.pathname);
      if (!pages.has(key)) pages.set(key, fetch(key === '/404.html/' ? '/404.html' : key, { credentials: 'same-origin' }).then((r) => (r.ok ? r.text() : Promise.reject(r.status))));
      const place = DATA.places[key];
      if (place) loadScene(place.scene);
      return pages.get(key);
    }

    let busy = false;
    async function go(href, { back = false, centre = [0.5, 0.5], push = true } = {}) {
      const u = new URL(href, location.href);
      const key = norm(u.pathname);
      const place = DATA.places[key];
      if (!place || busy) { if (!place) location.href = href; return; }
      busy = true;
      world.classList.add('flying');
      const htmlP = prefetch(u.href);
      const sceneP = loadScene(place.scene);
      // 1. the camera flies toward the door (or backs out)
      cam.k0 = centre;
      const leave = fly({ ms: back ? 420 : 560, ease: easeIn, from: 0, to: 1, onFrame: (v) => { cam.z0 = back ? -0.3 * v : 4.0 * v; } });
      document.body.classList.add('leaving');
      let html, s;
      try { [html, s] = await Promise.all([htmlP, sceneP]); } catch (err) { location.href = href; return; }
      await leave;
      // 2. the next place morphs in while the camera keeps going and settles
      next = { fx: place.fx };
      upload(s, 2, 3);
      cam.k1 = back ? [0.5, 0.5] : [0.5, 0.55];
      swap(html, u, push);
      const z0end = cam.z0;
      await fly({
        ms: back ? 620 : 720, ease: easeOut, from: 0, to: 1,
        onFrame: (v, t) => {
          cam.mix = Math.min(1, t / 0.45);
          cam.z0 = z0end + (back ? -0.2 : 1.2) * v;
          cam.z1 = back ? 0.9 * (1 - v) : -0.22 * (1 - v);
        },
      });
      // 3. the arrived scene becomes the current one
      cur = { scene: s, fx: place.fx };
      next = null;
      cam.mix = 0; cam.z0 = 0; cam.z1 = 0; cam.k0 = [0.5, 0.5];
      upload(s, 0, 1);
      placeFrame();
      world.classList.remove('flying');
      world.dataset.scene = place.scene;
      busy = false;
      dirty = true;
    }

    function swap(html, u, push) {
      const doc = new DOMParser().parseFromString(html, 'text/html');
      const main = $('main'), nmain = $('main', doc);
      if (!nmain) { location.href = u.href; return; }
      main.replaceWith(nmain);
      const spots = $('.world-spots', world), nspots = $('.world-spots', doc);
      if (spots && nspots) { spots.replaceWith(nspots); wireSpots(world); }
      requestAnimationFrame(placeTags);
      const edges = $('.world-edges'), nedges = $('.world-edges', doc);
      if (edges && nedges) edges.replaceWith(nedges);
      hoverRect = null;
      document.title = doc.title;
      const desc = $('meta[name="description"]'), ndesc = $('meta[name="description"]', doc);
      if (desc && ndesc) desc.setAttribute('content', ndesc.getAttribute('content'));
      const place = $('.site-head .place'), nplace = $('.site-head .place', doc);
      if (place && nplace) place.textContent = nplace.textContent;
      $$('.menu a, .mobile-nav a').forEach((a) => {
        if (norm(new URL(a.href).pathname) === norm(u.pathname)) a.setAttribute('aria-current', 'page'); else a.removeAttribute('aria-current');
      });
      if (push) history.pushState({ world: true }, '', u.pathname + u.hash);
      if (window.AOS && window.AOS.lenis) window.AOS.lenis.scrollTo(0, { immediate: true }); else scrollTo(0, 0);
      document.body.classList.remove('leaving');
      // the place's words rise in, then everything below reveals as usual
      const hero = $('main > section:first-child');
      if (hero) {
        $$(':scope > .wrap > *, :scope > .wrap > div > *', hero).forEach((el, i) => {
          el.animate([{ opacity: 0, transform: 'translateY(14px)' }, { opacity: 1, transform: 'none' }],
            { duration: 520, delay: 220 + i * 60, easing: 'cubic-bezier(0.23, 1, 0.32, 1)', fill: 'backwards' });
        });
      }
      if (window.AOS) window.AOS.init();
      const h1 = $('main h1');
      if (h1) { h1.setAttribute('tabindex', '-1'); h1.focus({ preventScroll: true }); }
    }

    // Links into another place fly there; everything else navigates as usual.
    document.addEventListener('click', (e) => {
      if (!root.classList.contains('world-on')) return;
      const a = e.target.closest('a[href]');
      if (!a || e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey || a.target || a.hasAttribute('download')) return;
      const u = new URL(a.href, location.href);
      if (u.origin !== location.origin || !DATA.places[norm(u.pathname)]) return;
      if (norm(u.pathname) === norm(location.pathname)) return;
      e.preventDefault();
      let centre = [0.5, 0.5];
      if (a.classList.contains('spot')) { const r = spotRect(a); centre = [(r[0] + r[2]) / 2, (r[1] + r[3]) / 2]; }
      closeMap();
      go(u.href, { centre });
    });
    document.addEventListener('pointerover', (e) => {
      const a = e.target.closest && e.target.closest('a[href]');
      if (a) prefetch(a.href);
    });
    addEventListener('popstate', () => {
      if (!root.classList.contains('world-on')) { location.reload(); return; }
      if (DATA.places[norm(location.pathname)]) go(location.href, { back: true, push: false });
    });
    history.replaceState({ world: true }, '');
  }
})();
