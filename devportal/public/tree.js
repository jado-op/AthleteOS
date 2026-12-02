// Top-down diagrams: rows of HTML nodes ([data-id]) with curved wires between
// them, drawn in an SVG behind. Rows wrap on narrow screens; wires follow the
// real node positions. Hovering a node lights its whole path up and down.

/** Rows of nodes as HTML. layers: [{ title, nodes: [{ id, html, cls }] }] */
export function layersHTML(layers) {
  return layers.map((layer) => `
    <div class="layer">
      ${layer.title ? `<div class="layer-title">${layer.title}</div>` : ''}
      <div class="row">${layer.nodes.map((n) => `<div class="tnode ${n.cls || ''}" data-id="${n.id}">${n.html}</div>`).join('')}</div>
    </div>`).join('');
}

/** Draws wires between [data-id] elements anywhere inside `host`. edges: [[fromId, toId, cls]] */
export function wire(host, edges) {
  host.classList.add('tree');
  let svg = host.querySelector(':scope > svg.wires');
  if (!svg) { svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg'); svg.classList.add('wires'); svg.setAttribute('aria-hidden', 'true'); host.prepend(svg); }
  const byId = new Map([...host.querySelectorAll('[data-id]')].map((el) => [el.dataset.id, el]));
  const live = edges.filter(([a, b]) => byId.has(a) && byId.has(b));

  function draw() {
    const box = host.getBoundingClientRect();
    svg.setAttribute('width', host.scrollWidth);
    svg.setAttribute('height', host.scrollHeight);
    svg.innerHTML = live.map(([a, b, cls]) => {
      const ra = byId.get(a).getBoundingClientRect(), rb = byId.get(b).getBoundingClientRect();
      if (!ra.width || !rb.width) return '';
      const x1 = ra.left + ra.width / 2 - box.left, y1 = ra.bottom - box.top;
      const x2 = rb.left + rb.width / 2 - box.left, y2 = rb.top - box.top;
      const dy = Math.max(24, (y2 - y1) / 2);
      return `<path data-a="${a}" data-b="${b}" class="${cls || ''}" d="M${x1},${y1} C${x1},${y1 + dy} ${x2},${y2 - dy} ${x2},${y2}"/>`;
    }).join('');
  }

  const up = new Map(), down = new Map();
  for (const [a, b] of live) {
    if (!down.has(a)) down.set(a, []); down.get(a).push(b);
    if (!up.has(b)) up.set(b, []); up.get(b).push(a);
  }
  const walk = (start, graph) => {
    const seen = new Set([start]), stack = [start];
    while (stack.length) for (const n of graph.get(stack.pop()) || []) if (!seen.has(n)) { seen.add(n); stack.push(n); }
    return seen;
  };
  host.onmouseover = (e) => {
    const node = e.target.closest('[data-id]');
    if (!node || !host.contains(node) || e.target.closest('select, input, label, button.inline')) return;
    const id = node.dataset.id;
    const on = new Set([...walk(id, up), ...walk(id, down)]);
    host.classList.add('focus');
    byId.forEach((el, key) => el.classList.toggle('lit', on.has(key)));
    svg.querySelectorAll('path').forEach((p) => p.classList.toggle('lit', on.has(p.dataset.a) && on.has(p.dataset.b)));
  };
  host.onmouseleave = () => {
    host.classList.remove('focus');
    byId.forEach((el) => el.classList.remove('lit'));
    svg.querySelectorAll('path').forEach((p) => p.classList.remove('lit'));
  };

  requestAnimationFrame(draw);
  if (host._ro) host._ro.disconnect();
  host._ro = new ResizeObserver(() => requestAnimationFrame(draw));
  host._ro.observe(host);
  return draw;
}

/** A whole diagram in one host. */
export function renderTree(host, { layers, edges }) {
  host.innerHTML = layersHTML(layers);
  return wire(host, edges);
}
