/* foot.js · FT-1 (25 Dec 2026) · FT-2 (27 Dec 2026: seven more rooms; two lines on a phone)
   The row of symbols at the foot of My Why, My Library, My Wealth and My Day (Today, Summaries, Export).
   This is the ONE place that row is kept. To add, rename or re-colour a section, change the list below and nothing else.

   How a page uses it: the page has an empty <nav class="ft8" data-here="why|library|wealth|day"></nav> and loads this file.
   The row shows every section EXCEPT the one named in data-here, so a page never links to itself.
   It only draws links. It reads nothing and writes nothing.
   If this file cannot be loaded, the page simply has no symbol row; everything else on the page works as before.

   Each symbol is the one its own room already uses, in that room's own colour (ink, tint). */
(function () {
  'use strict';
  var SECTIONS = [
    { key: 'why', rooms: [
      ['why.html?sec=priority', 'My Priority', '#5b4a86', '#e9e4f2', '<rect x="3.5" y="3.5" width="17" height="17" rx="2.2"/><path d="M12 3.5v17"/><path d="M3.5 12h17"/>'],
      ['why.html?sec=circle', 'My Circle', '#98455a', '#f7e2e7', '<circle cx="9" cy="8" r="3"/><path d="M3 20c0-3.3 2.7-5 6-5s6 1.7 6 5"/><path d="M16 5.2a3 3 0 0 1 0 5.6"/><path d="M18.5 20c0-2.6-1-4.2-2.5-5"/>'],
      ['why.html?sec=writings', 'My Writings', '#6D4E66', '#eae2e8', '<path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z"/>'],
      /* FT-2: the five below follow the first three (which keep their places), in the owner's order */
      ['why.html?sec=mantra', 'My Mantras', '#63682f', '#eceedd', '<path d="M10 11H6a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h3a1 1 0 0 1 1 1v6c0 2.7-1.3 4.3-4 5"/><path d="M19 11h-4a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h3a1 1 0 0 1 1 1v6c0 2.7-1.3 4.3-4 5"/>'],
      ['why.html?sec=dreams', 'My Bucket List', '#2f6f63', '#dcefe9', '<path d="M5 21V4"/><path d="M5 4h11l-2 4 2 4H5"/>'],
      ['why.html?sec=explore', 'My Explore List', '#1f6a63', '#dff0ed', '<circle cx="12" cy="12" r="9"/><path d="M12 3a15 15 0 0 1 0 18M12 3a15 15 0 0 0 0 18M3 12h18"/>'],
      ['why.html?sec=decisions', 'My Decisions', '#2f5187', '#d9e5f5', '<polyline points="20 6 9 17 4 12"/>'],
      ['why.html?sec=timeline', 'My Life Timeline', '#5F7355', '#e3e9df', '<path d="M7 3.5h10M7 20.5h10"/><path d="M8 3.5v2.8c0 2.2 4 3.5 4 5.7s-4 3.5-4 5.7v2.8"/><path d="M16 3.5v2.8c0 2.2-4 3.5-4 5.7s4 3.5 4 5.7v2.8"/>']
    ] },
    { key: 'library', rooms: [
      ['favourites.html?room=books', 'Books', '#7a4a2a', '#f1e4d6', '<path d="M4 4h3.2v16H4zM9 4h3.2v16H9z"/><path d="m14.6 4.6 3.3-.7 3 15.7-3.3.7z"/>'],
      ['favourites.html?room=podcasts', 'Podcasts', '#5b4a86', '#e9e4f3', '<circle cx="12" cy="12" r="1.8" fill="currentColor" stroke="none"/><path d="M8.8 8.8a4.6 4.6 0 0 0 0 6.4M15.2 8.8a4.6 4.6 0 0 1 0 6.4M5.9 5.9a8.8 8.8 0 0 0 0 12.2M18.1 5.9a8.8 8.8 0 0 1 0 12.2"/>'],
      ['favourites.html?room=learning', 'Learning Diary', '#5f6b3a', '#e9edd9', '<path d="M4 19V5a1 1 0 0 1 1-1h11l4 4v11a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1z"/><path d="M8 9h8M8 13h8M8 17h5"/>'],
      /* FT-2: a letter each, as in My Library (drawn as lettering, so filled and without an outline) */
      ['favourites.html?room=marathi', 'My Marathi', '#6b8a6e', '#e6efe4', '<text x="12" y="17.5" text-anchor="middle" font-size="16" font-weight="600" fill="currentColor" stroke="none" font-family="Noto Sans Devanagari, sans-serif">\u092e</text>'],
      ['favourites.html?room=english', 'My English', '#4a52a3', '#e5e7f6', '<text x="12" y="17" text-anchor="middle" font-size="13" font-weight="700" fill="currentColor" stroke="none" font-family="Fraunces, Georgia, serif">Aa</text>']
    ] },
    { key: 'wealth', rooms: [
      ['wealth.html', 'My Wealth', '#3f6b4a', '#e1efe2', '<path d="M3 17l6-6 4 4 8-8M15 7h6v6"/>']
    ] },
    { key: 'day', rooms: [
      ['myday.html', 'My Day', '#22315e', '#e1e7f4', '<rect x="3.5" y="5" width="17" height="15.5" rx="2.2"/><path d="M3.5 9.5h17M8 3v4M16 3v4"/><circle cx="12" cy="14.6" r="1.6" fill="currentColor" stroke="none"/>']
    ] }
  ];

  /* The row's own look. Kept here so every page draws it the same way. A page may add its own spacing around the row. */
  var CSS = '.ft8{display:flex;flex-wrap:wrap;justify-content:center;align-items:center;margin-top:12px}'
    + '.fg8{display:inline-flex;align-items:center}'
    + '.fx8{flex:none;width:1px;height:18px;margin:0 7px;background:#cfd7e5}'
    + '.fl8{display:inline-flex;align-items:center;justify-content:center;width:40px;height:40px;border-radius:50%;text-decoration:none}'
    + '.fl8 i{display:flex;align-items:center;justify-content:center;width:30px;height:30px;border-radius:50%;background:var(--t);color:var(--k);transition:transform .12s}'
    + '.fl8 svg{width:16px;height:16px;fill:none;stroke:currentColor;stroke-width:1.7;stroke-linecap:round;stroke-linejoin:round}'
    + '.fl8:hover i{transform:scale(1.15)}'
    + '.fl8:focus-visible{outline:2px solid #3b5a8a;outline-offset:1px}'
    + '@media (max-width:359px){.fx8{margin:0}}'      /* a narrow phone: seven symbols still fit one line */
    /* FT-2 (pick A): a section of eight fills a phone's line, so on a phone it takes the first line to itself and the rest sit on a second; a desktop keeps one line */
    + '@media (max-width:639px){.fg8.fw8{flex:0 0 100%;justify-content:center;min-width:0}.fg8.fw8+.fx8{display:none}'
    + '.fg8.fw8 .fl8{flex:0 1 40px;min-width:30px}}'    /* where the row is narrower than eight 40px boxes (a 320px phone, a page with wide margins) the eight share the line: each tap box narrows a little, never below its 30px circle, and stays 40px high */
    + '@media print{.ft8{display:none !important}}'
    + 'body.sx-sec .ft8,body.sx-pg .ft8{display:none !important}';      /* the older pages print through these two body classes */

  function link(r) {
    return '<a class="fl8" href="' + r[0] + '" target="_top" title="' + r[1] + '" aria-label="' + r[1] + '" style="--k:' + r[2] + ';--t:' + r[3] + '">'
      + '<i><svg viewBox="0 0 24 24" aria-hidden="true">' + r[4] + '</svg></i></a>';
  }
  function draw() {
    if (!document.getElementById('ft8css')) {
      var st = document.createElement('style');
      st.id = 'ft8css';
      st.textContent = CSS;
      document.head.appendChild(st);
    }
    var navs = document.querySelectorAll('nav.ft8[data-here]');
    for (var i = 0; i < navs.length; i++) {
      var here = navs[i].getAttribute('data-here');
      navs[i].innerHTML = SECTIONS.filter(function (s) { return s.key !== here; })
        .map(function (s) { return '<span class="fg8' + (s.rooms.length >= 8 ? ' fw8' : '') + '">' + s.rooms.map(link).join('') + '</span>'; })
        .join('<b class="fx8"></b>');
    }
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', draw);
  else draw();
})();
