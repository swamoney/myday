/* ============================================================================
   note-editor.js — MyDay shared rich-note editor ("NoteKit")
   ----------------------------------------------------------------------------
   ONE implementation of the notes editor, used by every room (Favourites,
   My Why roadmap, Circle pages, My Inner Life…). Fix things HERE, once.

   Include after config.js:   <script src="note-editor.js"></script>

   API (window.NoteEditor):
     .sanitize(html)      -> safe HTML (whitelist tags/classes; https-only media)
     .toHtml(value)       -> display HTML (legacy plain text auto-converted)
     .toPlain(value)      -> plain text (for previews & search)
     .toMarkdown(value)   -> Markdown (for exports; checklists/dividers included)
     .contentCSS()        -> CSS string for note content (for print windows)
     .mount(opts)         -> attach an editor. opts:
          toolbar   : element to build the toolbar into        (required)
          editor    : contenteditable element (the write view) (required)
          reader    : read-view element, checklist ticks live  (optional)
          onChange  : fn() called on any edit (debounce saves) (optional)
          onReaderChange: fn(cleanHtml) when a checkbox is
                          ticked in the READ view              (optional)
        returns { refresh(), focusEnd(), destroyPopovers() }

   STORED-CONTENT CLASS NAMES (do not rename — they live inside saved notes):
     tc-rose/sage/plum/gold/blue/grey · hl-yellow/green/pink/blue/grey
     fr-check · fr-cb · done
   Colours are CLASSES, not inline hex, so a palette change here restyles
   every note ever written.

   NOTE (2032 self): formatting runs on document.execCommand — deprecated but
   universally supported. If it ever breaks, replace ONLY the exec() calls
   below; the storage format and everything else stands.
   ========================================================================== */
(function () {
  'use strict';

  /* ---------- palettes (single source of truth) ---------- */
  var TEXT_SW = [
    { key: 'none', css: '' },
    { key: 'rose', css: '#c2415c' }, { key: 'sage', css: '#5a7050' },
    { key: 'plum', css: '#6d5474' }, { key: 'gold', css: '#8a6f43' },
    { key: 'blue', css: '#3a5b9c' }, { key: 'grey', css: '#8a94a8' }
  ];
  var HIGH_SW = [
    { key: 'none', css: '' },
    { key: 'yellow', css: '#fdf3c9' }, { key: 'green', css: '#e2efe7' },
    { key: 'pink', css: '#fbe4ea' },   { key: 'blue', css: '#e3e9f5' },
    { key: 'grey', css: '#ecebe5' }
  ];
  var CLASS_OK = /^(tc-(rose|sage|plum|gold|blue|grey)|hl-(yellow|green|pink|blue|grey)|fr-check|fr-cb|done)$/;
  var ALLOWED = { B:1, STRONG:1, I:1, EM:1, U:1, S:1, STRIKE:1, DEL:1, H3:1, UL:1, OL:1, LI:1,
                  BLOCKQUOTE:1, P:1, BR:1, IMG:1, A:1, DIV:1, SPAN:1, HR:1, FIGURE:1 };

  function esc(s) {
    return String(s == null ? '' : s)
      .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }
  function looksHtml(s) {
    // NK-E1 (2 Jan 2027): a note typed as one plain line is stored with no tag, but with the browser's own codes ("&nbsp;", "&amp;") - that is still the editor's HTML
    return /<(p|br|b|i|u|h3|ul|ol|li|blockquote|strong|em|img|div|hr|a|span)\b/i.test(s || '') || /&(nbsp|amp|lt|gt|quot|#\d+);/.test(s || '');
  }

  /* ---------- format conversions ---------- */
  function toHtml(v) {
    v = String(v || '');
    if (!v.trim()) return '';
    if (looksHtml(v)) return /<[a-z]/i.test(v) ? v : '<p>' + v + '</p>';
    return '<p>' + esc(v).replace(/\n{2,}/g, '</p><p>').replace(/\n/g, '<br>') + '</p>';
  }

  function sanitize(html) {
    var box = document.createElement('div');
    box.innerHTML = String(html || '');
    (function walk(node) {
      Array.prototype.slice.call(node.childNodes).forEach(function (ch) {
        if (ch.nodeType === 8) { node.removeChild(ch); return; }          // comments
        if (ch.nodeType !== 1) return;                                    // text ok
        if (!ALLOWED[ch.tagName]) {                                       // unwrap
          while (ch.firstChild) node.insertBefore(ch.firstChild, ch);
          node.removeChild(ch); return;
        }
        /* Chrome writes strikethrough as an inline STYLE, not a tag; convert it
           to a real <s> before the style attribute is stripped below. */
        var deco = (ch.getAttribute('style') || '').toLowerCase();
        if (deco.indexOf('line-through') !== -1 && ch.tagName !== 'S' && ch.tagName !== 'STRIKE' && ch.tagName !== 'DEL') {
          var sWrap = document.createElement('s');
          while (ch.firstChild) sWrap.appendChild(ch.firstChild);
          ch.appendChild(sWrap);
        }
        /* IN-1: a figure with data-at is an album token - the body stores it
           NAKED (no dressed innards, no signed URLs, no classes) and render
           dresses it fresh. Everything else about it is stripped. */
        if (ch.tagName === 'FIGURE') {
          var tok = ch.getAttribute('data-at');
          if (tok) {
            while (ch.firstChild) ch.removeChild(ch.firstChild);
            /* IN-2: data-w (a whole percent, 10..100) is the one other thing a token keeps */
            var wv = parseInt(ch.getAttribute('data-w') || '', 10);
            var al = String(ch.getAttribute('data-al') || '').toLowerCase();   /* IN-3: l | r; absent = centre */
            /* the print (Sep 2026): fit, size and the centre ride the token too */
            var pf = String(ch.getAttribute('data-fit') || '').toLowerCase();
            var ps = String(ch.getAttribute('data-sz') || '').toLowerCase();
            var px = parseInt(ch.getAttribute('data-x') || '', 10), py = parseInt(ch.getAttribute('data-y') || '', 10);
            Array.prototype.slice.call(ch.attributes).forEach(function (a) {
              if (a.name.toLowerCase() !== 'data-at') ch.removeAttribute(a.name);
            });
            if (wv >= 10 && wv < 100) ch.setAttribute('data-w', String(wv));
            if ((al === 'l' || al === 'r') && wv >= 10 && wv < 100) ch.setAttribute('data-al', al);
            if (pf === 'fit') ch.setAttribute('data-fit', 'fit');
            if (ps === 'm' || ps === 'xl') ch.setAttribute('data-sz', ps);
            if (px >= 0 && px <= 100 && px !== 50) ch.setAttribute('data-x', String(px));
            if (py >= 0 && py <= 100 && py !== 50) ch.setAttribute('data-y', String(py));
            return;
          }
          while (ch.firstChild) node.insertBefore(ch.firstChild, ch);
          node.removeChild(ch); return;
        }
        Array.prototype.slice.call(ch.attributes).forEach(function (a) {
          var n = a.name.toLowerCase();
          var okImg = ch.tagName === 'IMG' && (n === 'src' || n === 'alt');
          var okA   = ch.tagName === 'A' && n === 'href';
          var okCls = n === 'class';
          var okCe  = n === 'contenteditable' && ch.classList.contains('fr-cb');
          if (!okImg && !okA && !okCls && !okCe) ch.removeAttribute(a.name);
        });
        if (ch.hasAttribute('class')) {
          var keep = (ch.getAttribute('class') || '').split(/\s+/).filter(function (c) { return CLASS_OK.test(c); });
          if (keep.length) ch.setAttribute('class', keep.join(' '));
          else ch.removeAttribute('class');
        }
        if (ch.tagName === 'IMG') {
          if (!/^https?:\/\//i.test(ch.getAttribute('src') || '')) { node.removeChild(ch); return; }
        }
        if (ch.tagName === 'A') {
          var hr = ch.getAttribute('href') || '';
          if (!/^https?:\/\//i.test(hr)) ch.removeAttribute('href');
          else { ch.setAttribute('target', '_blank'); ch.setAttribute('rel', 'noopener noreferrer'); }
        }
        if (ch.classList.contains('fr-cb')) ch.setAttribute('contenteditable', 'false');
        walk(ch);
      });
    })(box);
    return box.innerHTML;
  }

  function toPlain(v) {
    var s = String(v || '');
    if (!looksHtml(s)) return s;
    var box = document.createElement('div');
    box.innerHTML = s;
    return (box.textContent || '').replace(/\s+/g, ' ').trim();
  }

  function toMarkdown(v) {
    var s = String(v || '');
    if (!s.trim()) return '';
    if (!looksHtml(s)) return s;
    var box = document.createElement('div');
    box.innerHTML = sanitize(s);
    var lines = [];
    function inline(node) {
      var out = '';
      node.childNodes.forEach(function (ch) {
        if (ch.nodeType === 3) { out += ch.textContent; return; }
        if (ch.nodeType !== 1) return;
        var t = ch.tagName, inner = inline(ch);
        if (t === 'B' || t === 'STRONG') out += '**' + inner + '**';
        else if (t === 'S' || t === 'STRIKE' || t === 'DEL') out += '~~' + inner + '~~';
        else if (t === 'I' || t === 'EM') out += '*' + inner + '*';
        else if (t === 'A') out += '[' + inner + '](' + (ch.getAttribute('href') || '') + ')';
        else if (t === 'IMG') out += '![' + (ch.getAttribute('alt') || '') + '](' + (ch.getAttribute('src') || '') + ')';
        else if (t === 'BR') out += '  \n';
        else out += inner;                                   // U + colour spans: text survives
      });
      return out;
    }
    box.childNodes.forEach(function (node) {
      if (node.nodeType === 3) { var t0 = node.textContent.trim(); if (t0) lines.push(t0); return; }
      if (node.nodeType !== 1) return;
      var t = node.tagName;
      if (t === 'H3') lines.push('## ' + inline(node));
      else if (t === 'BLOCKQUOTE') lines.push('> ' + inline(node).replace(/\n/g, '\n> '));
      else if (t === 'HR') lines.push('---');
      else if (t === 'UL' && node.classList.contains('fr-check')) {
        node.querySelectorAll(':scope > li').forEach(function (li) {
          var done = li.classList.contains('done');
          var clone = li.cloneNode(true);
          clone.querySelectorAll('.fr-cb').forEach(function (c) { c.remove(); });
          lines.push('- [' + (done ? 'x' : ' ') + '] ' + inline(clone).trim());
        });
      }
      else if (t === 'UL') node.querySelectorAll(':scope > li').forEach(function (li) { lines.push('- ' + inline(li)); });
      else if (t === 'OL') { var i = 1; node.querySelectorAll(':scope > li').forEach(function (li) { lines.push((i++) + '. ' + inline(li)); }); }
      else if (t === 'IMG') lines.push('![' + (node.getAttribute('alt') || '') + '](' + (node.getAttribute('src') || '') + ')');
      else lines.push(inline(node));
      lines.push('');
    });
    return lines.join('\n').replace(/\n{3,}/g, '\n\n').trim();
  }

  /* ---------- content CSS (also used by print windows) ---------- */
  function contentCSS(scope) {
    var S = scope || '.nk-content';
    return [
      S + ' h3{font-size:1.17em;font-weight:600;margin:18px 0 6px;line-height:1.3}',
      S + ' blockquote{margin:12px 0;padding:4px 0 4px 16px;border-left:3px solid #e0c98a;color:#5a6478;font-style:italic}',
      S + ' ul{margin:10px 0;padding-left:24px}',
      S + ' ol{margin:10px 0;padding-left:26px}',
      S + ' li{margin:4px 0}',
      S + ' b,' + S + ' strong{font-weight:700}',
      S + ' a{color:#3a5b9c;text-decoration:underline}',
      S + ' img{max-width:100%;height:auto;border-radius:10px;margin:12px 0;display:block}',
      S + ' hr{border:none;border-top:1px solid #e2e8f0;margin:22px 0}',
      S + ' .tc-rose{color:#c2415c}' , S + ' .tc-sage{color:#5a7050}',
      S + ' .tc-plum{color:#6d5474}' , S + ' .tc-gold{color:#8a6f43}',
      S + ' .tc-blue{color:#3a5b9c}' , S + ' .tc-grey{color:#8a94a8}',
      S + ' .hl-yellow{background:#fdf3c9;padding:1px 3px;border-radius:3px}',
      S + ' .hl-green{background:#e2efe7;padding:1px 3px;border-radius:3px}',
      S + ' .hl-pink{background:#fbe4ea;padding:1px 3px;border-radius:3px}',
      S + ' .hl-blue{background:#e3e9f5;padding:1px 3px;border-radius:3px}',
      S + ' .hl-grey{background:#ecebe5;padding:1px 3px;border-radius:3px}',
      S + ' ul.fr-check{list-style:none;padding-left:2px;margin:10px 0}',
      S + ' ul.fr-check>li{display:flex;align-items:flex-start;gap:9px;margin:6px 0}',
      S + ' .fr-cb{flex-shrink:0;width:19px;height:19px;margin-top:4px;border:1.7px solid #cdd6e3;border-radius:5px;display:inline-block;cursor:pointer;position:relative;background:#fff}',
      S + ' .fr-cb:hover{border-color:#3d7a5c}',
      S + ' li.done>.fr-cb{background:#3d7a5c;border-color:#3d7a5c}',
      S + " li.done>.fr-cb:after{content:'';position:absolute;left:5px;top:1px;width:5px;height:10px;border:solid #fff;border-width:0 2px 2px 0;transform:rotate(45deg)}",
      S + ' li.done{color:#9aa4ba;text-decoration:line-through}'
    ].join('\n');
  }

  /* ---------- UI CSS (toolbar / popovers / dialogs), injected once ---------- */
  var UI_CSS = [
    '.nk-toolbar{position:relative;display:flex;gap:2px;align-items:center;flex-wrap:wrap;padding:5px;background:#f4f7fb;border:1px solid #e6ecf5;border-radius:10px}',
    '.nk-b{min-width:32px;height:32px;padding:0 8px;border:none;background:transparent;border-radius:7px;color:#3a4560;cursor:pointer;font-size:15px;display:inline-flex;align-items:center;justify-content:center;font-family:inherit}',
    '.nk-b:hover{background:#e3e9f2}',
    '.nk-b.on{background:#0F2D5C;color:#fff}',
    '.nk-b.can{background:#fdf3d3;color:#9a7b1a}',
    '.nk-b.off{color:#c3ccdb;cursor:default}',
    '.nk-b.off:hover{background:transparent}',
    '.nk-b svg{width:17px;height:17px}',
    '.nk-sep{width:1px;height:20px;background:#dce3ee;margin:0 4px}',
    '.nk-pop{position:absolute;top:44px;left:6px;background:#fff;border:1px solid #dce3ee;border-radius:11px;box-shadow:0 12px 28px rgba(20,30,60,.16);padding:9px;display:flex;gap:6px;flex-wrap:wrap;width:186px;z-index:30}',
    '.nk-pop.hidden{display:none}',
    '.nk-sw{width:26px;height:26px;border-radius:7px;border:1px solid rgba(0,0,0,.10);cursor:pointer;display:flex;align-items:center;justify-content:center;font-size:11px;font-weight:700;font-family:inherit}',
    '.nk-sw.none{background:#fff;color:#8a94a8;font-size:14px}',
    '.nk-sw:hover{transform:scale(1.08)}',
    '.nk-content[contenteditable]:empty:before{content:attr(data-placeholder);color:#c3ccdb;font-style:italic}',
    '.nk-content[contenteditable]{outline:none}',
    /* dialogs — self-contained, above any full-screen reader */
    '.nk-overlay{position:fixed;inset:0;background:rgba(10,19,37,.45);backdrop-filter:blur(4px);z-index:900;display:flex;align-items:flex-start;justify-content:center;padding:60px 14px;overflow-y:auto}',
    '.nk-overlay.hidden{display:none}',
    '.nk-modal{width:100%;max-width:420px;background:#fff;border-radius:16px;padding:22px 20px;box-shadow:0 30px 70px rgba(10,20,40,.35);font-family:inherit}',
    '.nk-mt{font-size:18px;font-weight:600;color:#182233;margin-bottom:2px}',
    '.nk-ms{font-size:11px;letter-spacing:.1em;text-transform:uppercase;color:#8189a0;margin-bottom:14px}',
    '.nk-fld{margin-bottom:12px}',
    '.nk-fld label{display:block;font-size:10px;font-weight:600;letter-spacing:.1em;text-transform:uppercase;color:#8189a0;margin-bottom:5px}',
    '.nk-fld input{width:100%;background:#f4f7fb;border:1px solid #dce3ee;border-radius:9px;padding:10px 12px;font-size:14px;color:#182233;font-family:inherit;box-sizing:border-box}',
    '.nk-fld input:focus{outline:none;border-color:#c9a94a;background:#fff}',
    '.nk-err{font-size:12px;color:#8A1F1A;background:#FCE9E2;border-radius:6px;padding:6px 10px;margin-bottom:10px}',
    '.nk-find{font-size:11.5px;color:#8a94a8;margin:-4px 0 12px}',
    '.nk-find a{color:#3a5b9c;font-weight:600;text-decoration:none}',
    '.nk-find a:hover{text-decoration:underline}',
    '.nk-find-tip{display:block;margin-top:3px;font-size:10.5px;color:#b0b8c8}',
    '.nk-content img.nk-img-sel{outline:3px solid #c9a94a;outline-offset:2px}',
    '.nk-imgdel{position:fixed;z-index:950;display:none;align-items:center;gap:6px;font-family:inherit;font-size:12px;font-weight:600;color:#8A1F1A;background:#fff;border:1px solid #e8c9c4;border-radius:8px;padding:6px 11px;cursor:pointer;box-shadow:0 6px 18px rgba(20,30,60,.18)}',
    '.nk-imgdel.show{display:inline-flex}',
    '.nk-err.hidden{display:none}',
    '.nk-actions{display:flex;align-items:center;gap:8px;margin-top:16px}',
    '.nk-btn{font-family:inherit;font-size:13px;font-weight:600;border-radius:9px;padding:9px 16px;cursor:pointer;border:1px solid #dce3ee;background:#fff;color:#3a4560}',
    '.nk-btn.pri{background:#0F2D5C;border-color:#0F2D5C;color:#fff}',
    '.nk-btn.del{border-color:#e8c9c4;color:#8A1F1A;background:#fff}',
    '.nk-btn.hidden{display:none}',
    '.nk-hist{max-width:560px}',
    '.nk-vlist{max-height:56vh;overflow-y:auto;border:1px solid #e6ecf5;border-radius:11px}',
    '.nk-vempty{padding:18px 14px;font-size:12.5px;color:#8a94a8}',
    '.nk-vrow{border-top:1px solid #f0f3f8}',
    '.nk-vrow:first-child{border-top:none}',
    '.nk-vhead{display:flex;align-items:center;gap:10px;padding:10px 12px;font-size:12.5px;flex-wrap:wrap}',
    '.nk-vwhen{font-weight:600;color:#28324B;min-width:150px}',
    '.nk-vmeta{flex:1;color:#8a94a8;font-size:11px}',
    '.nk-vact{font-family:inherit;font-size:11.5px;font-weight:600;color:#3a5b9c;background:none;border:none;cursor:pointer;padding:4px 6px}',
    '.nk-vact.pri{color:#9a7b1a;background:#fdf3d3;border-radius:7px;padding:5px 10px}',
    '.nk-vact:disabled{opacity:.6;cursor:default}',
    '.nk-vprev{padding:4px 14px 14px;font-family:Georgia,serif;font-size:14px;line-height:1.65;color:#3a4560;background:#fbfcfe;border-top:1px dashed #e6ecf5}',
    contentCSS('.nk-content')
  ].join('\n');

  var cssInjected = false;
  function injectStyles() {
    if (cssInjected) return;
    cssInjected = true;
    var st = document.createElement('style');
    st.setAttribute('data-note-editor', '1');
    st.textContent = UI_CSS;
    document.head.appendChild(st);
  }

  /* ---------- shared dialogs (built once, serve every instance) ---------- */
  var dlg = null;           // { imgOverlay, linkOverlay, … }
  var activeInst = null;    // which editor instance opened the dialog

  function buildDialogs() {
    if (dlg) return;
    var wrap = document.createElement('div');
    wrap.innerHTML =
      '<div class="nk-overlay hidden" data-nk="link">' +
        '<div class="nk-modal">' +
          '<div class="nk-mt">Add link</div><div class="nk-ms">attach a URL to the selected text</div>' +
          '<div class="nk-fld"><label>URL</label><input data-nk-f="linkUrl" placeholder="https://…" inputmode="url"></div>' +
          '<div class="nk-err hidden" data-nk-f="linkErr"></div>' +
          '<div class="nk-actions">' +
            '<button type="button" class="nk-btn del hidden" data-nk-f="linkRemove">Remove link</button>' +
            '<span style="flex:1"></span>' +
            '<button type="button" class="nk-btn" data-nk-f="linkCancel">Cancel</button>' +
            '<button type="button" class="nk-btn pri" data-nk-f="linkOk">Add</button></div>' +
        '</div></div>';
    document.body.appendChild(wrap);
    var f = function (k) { return wrap.querySelector('[data-nk-f="' + k + '"]'); };
    dlg = {
      root: wrap,
      link: wrap.querySelector('[data-nk="link"]'),
      linkUrl: f('linkUrl'), linkErr: f('linkErr'), linkRemove: f('linkRemove'),
      linkOk: f('linkOk')
    };
    f('linkCancel').addEventListener('click', function () { dlg.link.classList.add('hidden'); });
    dlg.link.addEventListener('click', function (e) { if (e.target === dlg.link) dlg.link.classList.add('hidden'); });

    f('linkOk').addEventListener('click', function () {
      if (!activeInst) return;
      var url = normUrl(dlg.linkUrl.value);
      if (!/^https?:\/\//i.test(url)) { dlg.linkErr.textContent = 'Enter a valid link (https://…)'; dlg.linkErr.classList.remove('hidden'); return; }
      dlg.link.classList.add('hidden');
      activeInst.applyLink(url);
    });
    f('linkRemove').addEventListener('click', function () {
      if (!activeInst) return;
      dlg.link.classList.add('hidden');
      activeInst.removeLink();
    });

    /* floating "Remove image" button — appears when an image is tapped */
    var del = document.createElement('button');
    del.type = 'button';
    del.className = 'nk-imgdel';
    del.innerHTML = '\u2715 Remove image';
    document.body.appendChild(del);
    dlg.imgDel = del;
    del.addEventListener('mousedown', function (e) { e.preventDefault(); });
    del.addEventListener('click', function () {
      if (dlg._selImg && dlg._selImg.parentNode) {
        var img = dlg._selImg;
        var owner = dlg._selOwner;
        if (owner && owner.recordNow) owner.recordNow();
        img.parentNode.removeChild(img);
        hideImgDel();
        if (owner && owner.onImgRemoved) owner.onImgRemoved();
      }
    });
    function hideImgDel() {
      if (dlg._selImg) dlg._selImg.classList.remove('nk-img-sel');
      dlg._selImg = null; dlg._selOwner = null;
      del.classList.remove('show');
    }
    dlg.hideImgDel = hideImgDel;
    window.addEventListener('scroll', hideImgDel, true);
    window.addEventListener('resize', hideImgDel);
    document.addEventListener('click', function (e) {
      if (e.target === del || e.target.closest('.nk-imgdel')) return;
      if (e.target.tagName === 'IMG') return;             // image taps handled per-instance
      hideImgDel();
    });
  }


  /* Accept the photo PAGE link (what you naturally copy, esp. on a phone) and
     convert it to the direct image. Known stable patterns:
       unsplash.com/photos/<slug>            -> <same>/download   (302 to image)
       pexels.com/photo/...-<id>/            -> images.pexels.com/photos/<id>/pexels-photo-<id>.jpeg
       commons.wikimedia.org/wiki/File:<n>   -> Special:FilePath/<n> (302 to file)
     If a pattern ever changes, pasting the raw image address still works. */
  function normUrl(u) {
    u = String(u || '').trim();
    if (u && !/^https?:\/\//i.test(u) && /^[\w-]+(\.[\w-]+)+/.test(u)) u = 'https://' + u;
    return u;
  }


  /* ---------- version history (Option B, decided Jul 2026) ----------
     One shared note_versions table serves every room. The page connects a
     provider once; the module records pre-session snapshots, prunes to the
     newest 20 per note, and renders the History panel. Restore always saves
     the current text as a fresh version first, so nothing can be lost. */
  var V = { provider: null, MAX: 20 };
  function vCtx() { return V.provider ? V.provider() : null; }
  var versions = {
    connect: function (fn) { V.provider = fn; },
    record: function (source, sourceId, content) {
      var c = vCtx(); if (!c || !c.supa || !c.userId || content == null) return Promise.resolve();
      return c.supa.from('note_versions')
        .insert({ user_id: c.userId, source: source, source_id: String(sourceId), content: String(content) })
        .then(function () {
          return c.supa.from('note_versions').select('id')
            .eq('user_id', c.userId).eq('source', source).eq('source_id', String(sourceId))
            .order('saved_at', { ascending: false }).range(V.MAX, V.MAX + 60);
        })
        .then(function (q) {
          var ids = (q && q.data || []).map(function (r) { return r.id; });
          if (!ids.length) return null;
          return c.supa.from('note_versions').delete().in('id', ids).eq('user_id', c.userId);
        })
        .then(function () {}, function () {});
    },
    list: function (source, sourceId) {
      var c = vCtx(); if (!c || !c.supa || !c.userId) return Promise.resolve([]);
      return c.supa.from('note_versions').select('id,content,saved_at')
        .eq('user_id', c.userId).eq('source', source).eq('source_id', String(sourceId))
        .order('saved_at', { ascending: false }).limit(V.MAX)
        .then(function (q) { return (q && q.data) || []; }, function () { return []; });
    }
  };

  var histDlg = null;
  function buildHistory() {
    if (histDlg) return;
    injectStyles();
    var wrap = document.createElement('div');
    wrap.className = 'nk-overlay hidden';
    wrap.innerHTML =
      '<div class="nk-modal nk-hist">' +
        '<div class="nk-mt">History</div>' +
        '<div class="nk-ms" data-h="sub">newest first &middot; last ' + V.MAX + ' kept</div>' +
        '<div class="nk-vlist" data-h="list"></div>' +
        '<div class="nk-actions"><span style="flex:1"></span>' +
          '<button type="button" class="nk-btn" data-h="close">Close</button></div>' +
      '</div>';
    document.body.appendChild(wrap);
    histDlg = { root: wrap,
      list: wrap.querySelector('[data-h="list"]'),
      close: wrap.querySelector('[data-h="close"]') };
    histDlg.close.addEventListener('click', function () { wrap.classList.add('hidden'); });
    wrap.addEventListener('click', function (e) { if (e.target === wrap) wrap.classList.add('hidden'); });
  }
  function fmtWhen(iso) {
    try {
      return new Date(iso).toLocaleString(undefined,
        { day: 'numeric', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' });
    } catch (e) { return String(iso || ''); }
  }
  function openHistory(opts) {
    buildHistory();
    var box = histDlg.list;
    box.innerHTML = '<div class="nk-vempty">Loading&hellip;</div>';
    histDlg.root.classList.remove('hidden');
    versions.list(opts.source, opts.sourceId).then(function (rows) {
      if (!rows.length) {
        box.innerHTML = '<div class="nk-vempty">No versions yet. One is kept each time an editing session changes this note.</div>';
        return;
      }
      box.innerHTML = rows.map(function (r, i) {
        var words = toPlain(r.content).split(/\s+/).filter(Boolean).length;
        return '<div class="nk-vrow" data-i="' + i + '">' +
          '<div class="nk-vhead">' +
            '<span class="nk-vwhen">' + esc(fmtWhen(r.saved_at)) + '</span>' +
            '<span class="nk-vmeta">' + words + ' words</span>' +
            '<button type="button" class="nk-vact" data-view="' + i + '">View</button>' +
            '<button type="button" class="nk-vact pri" data-restore="' + i + '">Restore</button>' +
          '</div>' +
          '<div class="nk-vprev hidden nk-content" data-prev="' + i + '"></div>' +
        '</div>';
      }).join('');
      box.querySelectorAll('[data-view]').forEach(function (b) {
        b.addEventListener('click', function () {
          var i = b.dataset.view;
          var p = box.querySelector('[data-prev="' + i + '"]');
          var showing = !p.classList.contains('hidden');
          box.querySelectorAll('.nk-vprev').forEach(function (x) { x.classList.add('hidden'); });
          box.querySelectorAll('[data-view]').forEach(function (x) { x.textContent = 'View'; });
          if (!showing) { p.innerHTML = toHtml(rows[i].content) || '<i>(empty)</i>'; p.classList.remove('hidden'); b.textContent = 'Hide'; }
        });
      });
      box.querySelectorAll('[data-restore]').forEach(function (b) {
        b.addEventListener('click', function () {
          var r = rows[b.dataset.restore];
          b.textContent = 'Restoring\u2026'; b.disabled = true;
          var cur = opts.getCurrent ? opts.getCurrent() : null;
          var pre = (cur != null && cur !== r.content)
            ? versions.record(opts.source, opts.sourceId, cur)   // current is preserved first
            : Promise.resolve();
          pre.then(function () {
            if (opts.applyRestore) opts.applyRestore(r.content);
            histDlg.root.classList.add('hidden');
          });
        });
      });
    });
  }


  /* ---------- print/PDF opener ----------
     Mobile browsers often show a BLANK tab for window.open('')+document.write.
     A Blob URL is a real document, so it renders everywhere. The page keeps its
     own auto-print script; if a mobile browser ignores scripted print, the
     content is still fully visible for Share -> Print / Save as PDF. */
  function openPrint(fullHtml) {
    try {
      var blob = new Blob([String(fullHtml)], { type: 'text/html' });
      var url = URL.createObjectURL(blob);
      var w = window.open(url, '_blank');
      if (!w) { URL.revokeObjectURL(url); alert('Allow pop-ups to print / save as PDF.'); return; }
      setTimeout(function () { URL.revokeObjectURL(url); }, 60000);
    } catch (e) { alert('Could not open the print view.'); }
  }


  /* ---------- close-save protection ----------
     Pages register a dirty-probe (unsaved changes?) and a flush (save now).
     Leaving the tab: pending saves are flushed best-effort, and if anything is
     still unsaved or a save is mid-flight, the browser shows its own
     "leave site?" warning. Backgrounding the tab (visibilitychange -> hidden,
     the reliable event on mobile) flushes immediately. */
  var G = { probes: [], flushes: [], inflight: 0 };
  var guard = {
    register: function (probe, flush) {
      if (probe) G.probes.push(probe);
      if (flush) G.flushes.push(flush);
    },
    begin: function () { G.inflight++; },
    end: function () { G.inflight = Math.max(0, G.inflight - 1); },
    isDirty: function () {
      if (G.inflight > 0) return true;
      for (var i = 0; i < G.probes.length; i++) {
        try { if (G.probes[i]()) return true; } catch (e) {}
      }
      return false;
    }
  };
  function flushAll() { G.flushes.forEach(function (f) { try { f(); } catch (e) {} }); }
  window.addEventListener('beforeunload', function (e) {
    if (!guard.isDirty()) return;      // everything saved: leave silently
    flushAll();                        // genuinely unsaved: start best-effort saves
    e.preventDefault(); e.returnValue = ''; return '';
  });
  document.addEventListener('visibilitychange', function () {
    if (document.visibilityState === 'hidden') flushAll();
  });


  /* ---------- cross-device conflict protection ----------
     Optimistic locking: every save carries the updated_at stamp the note was
     LOADED with. If the row's stamp changed meanwhile (another device wrote),
     the update matches nothing, we fetch theirs, save BOTH texts to version
     history, and ask which to keep. Nothing can be silently overwritten. */
  function casSave(o) {
    var upd = {}; upd[o.field] = o.content; upd.updated_at = new Date().toISOString();
    var q = o.supa.from(o.table).update(upd).eq('id', o.id).eq('user_id', o.userId);
    if (o.loaded) q = q.eq('updated_at', o.loaded);
    return q.select().then(function (res) {
      if (res.error) throw res.error;
      if (res.data && res.data.length) return { ok: true, stamp: res.data[0].updated_at };
      return o.supa.from(o.table).select('*').eq('id', o.id).eq('user_id', o.userId).single()
        .then(function (r2) {
          if (r2.error || !r2.data) throw (r2.error || new Error('row gone'));
          return { conflict: true, theirs: r2.data };
        });
    });
  }
  function resolveConflict(o) {
    // Both versions are preserved BEFORE either wins — a conflict can never lose text.
    return versions.record(o.source, o.id, o.mine)
      .then(function () { return versions.record(o.source, o.id, o.theirs); })
      .then(function () {
        var keepMine = window.confirm(
          'This note was changed on another device since you opened it.\n\n' +
          'OK \u2014 keep THIS device\u2019s text (the other version stays in History)\n' +
          'Cancel \u2014 load the OTHER device\u2019s text (this text stays in History)');
        return keepMine ? Promise.resolve(o.onKeepMine()).then(function(){ return 'mine'; })
                        : Promise.resolve(o.onTakeTheirs()).then(function(){ return 'theirs'; });
      });
  }

  /* ---------- whole-library export ----------
     One Markdown file of every note in every room (Favourites, Inner Life,
     Roadmaps, Circle). My Wisdom is excluded: it archives third-party HTML
     pages, which belong in their own export, not a notes file. */
  // EVERY table the app writes to. Adding a table without adding it here means
  // that data sits outside every backup ever taken — silently.
  /* ND-185 (17 Dec 2026): the list now lives in ONE file, tables.js, shared with restore.html and audit.html.
     The 23 names below are a frozen safety net, used only if tables.js failed to load - and then the backup
     says so loudly, because the new My Day's tables are not in this short list. Never add a table here: add it to tables.js. */
  var EXPORT_TABLES_BUILTIN = ['entries','user_prefs','bookmarks','iw_entries','wip_notes',
                       'why_pillars','why_mantras','why_circle','why_priority',
                       'why_places','note_versions',
                       'wealth_holdings','wealth_snapshots','wealth_meta','money_decisions',
                       'why_journeys','why_decisions','why_decision_points','day_budgets',
                       'attachments',   /* GD-1: the album's rows (paths, captions) - files ride the album zip */
                       'why_mind','why_place_visits','why_bin'];   /* AUD-1 (10 Nov 2026): My Mind and the Explore List visits were missing from the complete backup */
  var SORT_BUILTIN = { entries:'entry_date', user_prefs:null, note_versions:'saved_at',
                       wealth_snapshots:'on_date', wealth_meta:null, why_journeys:'updated_at' };
  function _tableList() {   /* read at backup time, not at load time, so the order of the script tags cannot matter */
    var mt = (typeof window !== 'undefined' && Array.isArray(window.MYDAY_TABLES) && window.MYDAY_TABLES.length) ? window.MYDAY_TABLES : null;
    if (mt) return { shared: true, list: mt.map(function (t) { return { name: t.name, sort: t.sort, optional: !!t.optional }; }) };
    return { shared: false, list: EXPORT_TABLES_BUILTIN.map(function (n) {
      return { name: n, sort: SORT_BUILTIN.hasOwnProperty(n) ? SORT_BUILTIN[n] : 'created_at', optional: false }; }) };
  }
  /* A table that is not in the database at all. PostgREST says "Could not find the table ... in the schema cache" (PGRST205);
     Postgres itself says relation "..." does not exist (42P01). A missing COLUMN is a different thing and is not matched here. */
  function _tableMissing(e) {
    var code = String(e && e.code || ''), msg = String(e && e.message || e || '');
    return code === 'PGRST205' || code === '42P01' || /could not find the table/i.test(msg) || /relation .* does not exist/i.test(msg);
  }
  function _dl(name, text, type) {
    var blob = new Blob([text], { type: type });
    var url = URL.createObjectURL(blob);
    var a = document.createElement('a');
    a.href = url; a.download = name;
    document.body.appendChild(a); a.click(); document.body.removeChild(a);
    setTimeout(function () { URL.revokeObjectURL(url); }, 2000);
  }
  function _readme(day, jsonName, mdName) {
    return [
'=====================================================',
'  MYDAY \u2014 BACKUP FOLDER',
'  Created: ' + day,
'  READ THIS FIRST',
'=====================================================',
'',
'WHAT THIS IS',
'------------',
"A complete backup of the MyDay app: every note, journal",
'entry, favourite, plan \u2014 all rooms, all data.',
'',
'This backup is 3 files:',
'  1. ' + jsonName + '   <- THE IMPORTANT ONE (all data)',
'  2. ' + mdName + '     <- notes in human-readable form',
'  3. READ-ME-FIRST.txt        <- this note',
'',
'JUST WANT TO READ THE NOTES?',
'-----------------------------',
'Open the .md file. Any computer or phone can open it.',
'No app, no account, no internet needed.',
'(Daily logs and Wisdom pages live in the .json only.)',
'',
'THE 5 RULES  (DO / DON\u2019T)',
'-------------------------',
'DO   keep these files in a private, backed-up place',
'     (Google Drive or iCloud \u2014 never a public place).',
'DO   make a fresh export on the 1st of every month.',
'     Old ones can be deleted; keep the latest 2-3.',
'DO   test once a year: open the .md, check it reads fine.',
'DON\u2019T upload the .json ANYWHERE public (not GitHub,',
'     not email to strangers). It is your entire life',
'     in one file.',
'DON\u2019T edit or rename these files. Read: yes. Change: no.',
'',
'IF THE APP IS LOST \u2014 HOW TO BRING IT BACK',
'-----------------------------------------',
'You need three things. All free.',
'  A. These files (you have them \u2014 the hard part is done)',
'  B. The app\u2019s code:    github.com/swamoney/myday',
'  C. A database at:     supabase.com',
'',
'Steps, in plain words:',
'  1. Make a new free project at supabase.com',
'  2. In its "SQL Editor", open the file  sql/myday_setup.sql',
'     from the GitHub code (step B), paste it in, press RUN.',
'     This rebuilds the empty app \u2014 like new shelves.',
'  3. Put the new project\u2019s web address and key into the',
'     code file  config.js  (two lines \u2014 instructions are',
'     written inside that file).',
'  4. Open the app, create your login, sign in.',
'  5. Open the app\u2019s page  restore.html  and upload the',
'     .json file. This refills the shelves \u2014 every note,',
'     with its dates and colours.',
'',
'Not confident doing this alone? That is fine.',
'Show THIS NOTE and the .json file to any software',
'developer \u2014 or any AI assistant of your time \u2014 and say:',
'"Please restore this backup." This note plus that file',
'is everything they need. Expect it to take under an hour.',
'',
'FOR FAMILY',
'----------',
'If you are reading this on the owner\u2019s behalf: the .md',
'file is his writing \u2014 journals, notes, plans \u2014 readable',
'as-is. Nothing here needs a password to READ.',
'Treat it with care.',
'',
'=====================================================',
'  Three files. Everything safe.',
'====================================================='
    ].join('\n');
  }
  function exportLibrary() {
    var c = vCtx(); if (!c || !c.supa || !c.userId) { alert('Not signed in.'); return; }
    /* Supabase caps a plain select() at 1000 rows and says nothing about it.
       A backup that stops at 1000 looks perfectly healthy and is not. Page
       through in blocks until a short block comes back. */
    var TL = _tableList();
    function _fetchAll(tt) {
      var t = tt.name;
      var PAGE = 1000, rows = [], guard = 0;
      function step(from) {
        // Paging needs a stable sort, but the sort column differs per table
        // and two tables have none at all. ND-185: the column comes from tables.js.
        var col = tt.sort;
        var q = c.supa.from(t).select('*').eq('user_id', c.userId);
        if (col) q = q.order(col, { ascending: true, nullsFirst: true });
        return q.range(from, from + PAGE - 1)
          .then(function (r) {
            if (r && r.error) throw r.error;
            var got = (r && r.data) || [];
            rows = rows.concat(got);
            guard++;
            // A full block means there may be more; a short one means the end.
            if (got.length === PAGE && guard < 500) return step(from + PAGE);
            return { table: t, rows: rows, error: null };
          });
      }
      return step(0).then(null, function (e) {
        // ND-185: a table marked optional in tables.js that has not been created yet is not a problem - it is skipped
        // and named in the pack. A table NOT marked optional that is missing stays a loud problem.
        if (_tableMissing(e)) {
          if (tt.optional) return { table: t, rows: [], error: null, missing: true };
          return { table: t, rows: rows, error: 'THIS TABLE IS MISSING FROM THE DATABASE: ' + String(e && e.message || e) };
        }
        // A rejected sort must not cost us the table. Try again unsorted.
        var msg = String(e && e.message || e);
        if (/does not exist|column/i.test(msg)) {
          return c.supa.from(t).select('*').eq('user_id', c.userId).range(0, 99999)
            .then(function (r) {
              if (r && r.error) return { table: t, rows: [], error: String(r.error.message || r.error) };
              return { table: t, rows: (r && r.data) || [], error: null };
            });
        }
        return { table: t, rows: rows, error: msg };
      });
    }
    Promise.all(TL.list.map(_fetchAll)).then(function (results) {
      var day = new Date().toISOString().slice(0, 10);
      var jsonName = 'myday-' + day + '.json';
      var mdName = 'myday-' + day + '.md';

      /* ---- 1) the machine file: every table, every row, verbatim ---- */
      var pack = { app: 'MyDay', format: 1, exported: new Date().toISOString(), tables: {} };
      var problems = [], notCreated = [];
      results.forEach(function (r) {
        pack.tables[r.table] = r.rows;
        if (r.missing) notCreated.push(r.table);
        if (r.error) problems.push(r.table + ': ' + r.error);
      });
      if (!TL.shared) problems.push('tables.js did not load: this backup holds the 23 older tables only. The new My Day tables are NOT in it. Reload the Hub and back up again.');
      if (notCreated.length) pack.not_created = notCreated;   /* ND-185: optional tables that do not exist in the database yet */
      if (problems.length) pack.export_warnings = problems;
      _dl(jsonName, JSON.stringify(pack, null, 1), 'application/json;charset=utf-8');
      /* GD-1: the hub measures the words and sweeps the album from this same pack */
      try { if (typeof NoteEditor.onExportPack === 'function') NoteEditor.onExportPack(pack); } catch (e) {}

      /* ---- 2) the human file: the notes system as a readable book ---- */
      var by = {}; results.forEach(function (r) { by[r.table] = r.rows; });
      var bms = by.bookmarks || [], iw = by.iw_entries || [], pillars = by.why_pillars || [],
          circle = by.why_circle || [], mantras = by.why_mantras || [];
      var d = function (iso) { try { return new Date(iso).toLocaleDateString(undefined, { day: 'numeric', month: 'short', year: 'numeric' }); } catch (e) { return ''; } };
      var srt = function (arr) { return arr.slice().sort(function (a, b) { return String(a.created_at || '').localeCompare(String(b.created_at || '')); }); };
      var md = '# MyDay \u2014 all notes\n\n_Exported ' + d(new Date().toISOString()) +
        '. This file is the readable book: Favourites, Inner Life and ALL of My Why (pillars, decisions, bucket list, priority, explore list, My Mind, Think it through, minds, circle). The matching .json holds the FULL app losslessly, including the daily logs, My Wealth, settings and history. Photos are in the album zip._\n\n';

      md += '\n---\n\n# My Favourites\n';
      ['all-time','books','podcasts','marathi','movies','music'].forEach(function (s) {
        var list = srt(bms.filter(function (b) { return (b.section || 'all-time') === s; }));
        if (!list.length) return;
        md += '\n## ' + s + '\n';
        list.forEach(function (b) {
          md += '\n### ' + (b.title || '(untitled)') + '\n';
          var meta = [];
          if (b.created_at) meta.push('saved ' + d(b.created_at));
          if (b.type) meta.push(b.type);
          if (b.tags && b.tags.length) meta.push('tags: ' + [].concat(b.tags).join(', '));
          if (b.url) meta.push(b.url);
          if (b.source_url) meta.push('source: ' + b.source_url);
          if (meta.length) md += '_' + meta.join(' \u00b7 ') + '_\n';
          var body = toMarkdown(b.note);
          if (body) md += '\n' + body + '\n';
        });
      });

      md += '\n---\n\n# My Inner Life\n';
      srt(iw).forEach(function (e) {
        md += '\n## ' + (e.title || '(untitled)') + '\n';
        var meta = [];
        if (e.kind) meta.push(e.kind);
        if (e.created_at) meta.push('written ' + d(e.created_at));
        if (e.tags && e.tags.length) meta.push('tags: ' + [].concat(e.tags).join(', '));
        if (meta.length) md += '_' + meta.join(' \u00b7 ') + '_\n';
        if (e.essence) md += '\n> ' + e.essence + '\n';
        var body = toMarkdown(e.body);
        if (body) md += '\n' + body + '\n';
        /* BB-1 (7 Dec 2026): a trip's day book - each day, its lines and what it cost */
        var bk = e.days; if (typeof bk === 'string') { try { bk = JSON.parse(bk); } catch (x) { bk = null; } }
        if (bk && Array.isArray(bk.days) && bk.days.length) {
          if (e.trip_from) md += '\n_' + e.trip_from + (e.trip_to ? ' to ' + e.trip_to : '') + '_\n';
          bk.days.forEach(function (dy, di) {
            md += '\n**Day ' + (di + 1) + (dy.title ? ' \u2014 ' + dy.title : '') + '**\n';
            (dy.lines || []).forEach(function (l) { if (!l || (!l.t && (l.c == null || l.c === ''))) return;
              md += '- ' + (l.t || '') + (l.c != null && l.c !== '' && !isNaN(parseFloat(l.c)) ? ' \u2014 ' + (bk.currency || '\u20B9') + ' ' + l.c : '') + '\n'; });
          });
        }
      });

      md += '\n---\n\n# My Why \u2014 mantras\n';
      srt(mantras).forEach(function (m) {
        md += '\n> **' + (m.text || '') + '**' + (m.favourite ? ' \u2605' : '') + '\n';
        if (m.meaning) md += '>\n> ' + m.meaning + '\n';
        if (m.source) md += '>\n> _' + m.source + '_\n';
      });

      /* ===== BB-1 (7 Dec 2026, F1): the readable book carries ALL of My Why. Before this it had the essays, mantras and Circle only. ===== */
      var decs = by.why_decisions || [], pri = by.why_priority || [], places = by.why_places || [], visits = by.why_place_visits || [],
          knots = by.why_mind || [], wips = by.wip_notes || [], jrn = by.why_journeys || [];
      var story = {}; jrn.forEach(function (r) { if (r && String(r.body || '').trim()) story[String(r.entry_id)] = r.body; });
      var mon = function (m) { if (!m) return ''; var p = String(m).split('-'); try { return new Date(Number(p[0]), Number(p[1]) - 1, 1).toLocaleDateString('en-GB', { month: 'short', year: 'numeric' }); } catch (e) { return String(m); } };
      var day = function (v) { if (!v) return ''; try { var x = new Date(String(v).length === 10 ? v + 'T00:00:00' : v); return isNaN(x) ? String(v) : x.toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric' }); } catch (e) { return String(v); } };
      var plain = function (h) { return String(toMarkdown(h || '') || '').trim(); };
      var withStory = function (id) { var b = story[String(id)]; if (!b) return ''; var t = plain(b); return t ? '\n' + t.split('\n').map(function (l) { return '  ' + l; }).join('\n') + '\n' : ''; };

      md += '\n---\n\n# My Why — pillars\n';
      pillars.slice().sort(function (a, b) { return (a.sort_order || 0) - (b.sort_order || 0); }).forEach(function (p, pi) {
        var rd = null; try { rd = typeof p.roadmap === 'string' ? JSON.parse(p.roadmap || 'null') : p.roadmap; } catch (e) {}
        md += '\n## ' + (pi + 1) + '. ' + (p.label || p.num || '(pillar)') + '\n';
        if (p.current_status) md += '_' + p.current_status + '_\n';
        var nt = plain(p.notes); if (nt) md += '\n' + nt + '\n';
        var pp = (rd && rd.pp && typeof rd.pp === 'object') ? rd.pp : null;
        if (pp) {
          [['now', pp.nowLbl || 'Current focus'], ['toward', pp.toLbl || 'Next'], ['park', pp.parkLbl || 'Parked']].forEach(function (g) {
            var l = Array.isArray(pp[g[0]]) ? pp[g[0]] : []; if (!l.length) return;
            md += '\n### ' + g[1] + '\n';
            l.forEach(function (o) { if (!o) return; var t = typeof o === 'object' ? (o.t || '') : String(o);
              md += '- ' + t + '\n';
              if (o && Array.isArray(o.steps)) o.steps.forEach(function (z) { if (z && z.t) md += '  - [' + (z.done ? 'x' : ' ') + '] ' + z.t + '\n'; });
              if (o && o.id) md += withStory(o.id); });
          });
          var lg = (Array.isArray(pp.log) ? pp.log : []).slice().sort(function (a, b) { return String(b.m2 || b.m || '').localeCompare(String(a.m2 || a.m || '')); });
          if (lg.length) { md += '\n### The trail\n';
            lg.forEach(function (e) { if (!e) return; md += '- ' + (e.k === 'done' ? '✓ ' : '') + (e.t || '') + ' — ' + (e.m2 ? mon(e.m) + ' – ' + mon(e.m2) : mon(e.m)) + '\n' + withStory(e.id); }); }
        }
        if (rd && String(rd.essay || '').trim()) { var body = toMarkdown(rd.essay); if (body) md += '\n### Long-term roadmap\n\n' + body + '\n'; }
        ((rd && rd.milestones) || []).forEach(function (m) { md += '- ' + (m.y ? m.y + ' — ' : '') + (m.t || '') + '\n'; });
      });

      /* decisions and the Bucket List: every question and answer, the verdict, the dates, the story */
      var verdict = function (x) { return x.made === 'cancelled' ? 'Walked away' : x.made === 'quick' ? 'Went with my gut' : 'Took my time'; };
      var decLine = function (x) { var b = [];
        if (x.kind === 'dream') { b.push(x.status === 'trail' ? (x.made === 'cancelled' ? 'Let go' : 'Lived') : x.status === 'wip' ? 'On the way' : 'Someday'); }
        else b.push(x.status === 'trail' ? (x.made === 'cancelled' ? 'Walked away' : 'It happened') : x.status === 'wip' ? 'Decided, waiting for it to happen' : 'Thinking it through');
        if (x.decided_on && x.made !== 'cancelled') b.push(verdict(x).toLowerCase());
        // BKT-5: a Bucket List date kept as the 1st of a month means "month only" (DESIGN BKT-3), so it reads as the month, not as the 1st
        if (x.target_on) b.push((x.status === 'trail' ? 'planned for ' : 'by ') + (x.kind === 'dream' && String(x.target_on).slice(8, 10) === '01' ? mon(String(x.target_on).slice(0, 7)) : day(x.target_on)));
        // BKT-8: the separate "decide by" date, shown only while the choice is still open
        if (x.decide_on && x.status !== 'trail' && x.status !== 'wip') b.push('decide by ' + (x.kind === 'dream' && String(x.decide_on).slice(8, 10) === '01' ? mon(String(x.decide_on).slice(0, 7)) : day(x.decide_on)));
        if (x.decided_on) b.push('decided ' + day(x.decided_on));
        if (x.happened_on) b.push((x.made === 'cancelled' ? 'closed ' : 'happened ') + day(x.happened_on));
        if (Number(x.satisfaction)) b.push(x.satisfaction + ' of 5 stars');
        return b.join(' · '); };
      [['decision', 'My Decisions'], ['dream', 'My Bucket List']].forEach(function (g) {
        var rows = srt(decs.filter(function (x) { return (x.kind || 'decision') === g[0]; })); if (!rows.length) return;
        md += '\n---\n\n# ' + g[1] + '\n';
        rows.forEach(function (x) {
          md += '\n## ' + (x.title || '(untitled)') + '\n_' + decLine(x) + '_\n';
          if ((x.rating_note || '').trim()) md += '\n> ' + x.rating_note.trim() + '\n';
          var pts = Array.isArray(x.points) ? x.points.filter(function (t) { return String(t || '').trim(); }) : [];
          if (pts.length) { md += '\n**Key points**\n'; pts.forEach(function (t) { md += '- ' + t + '\n'; }); }
          var qa = (Array.isArray(x.answers) ? x.answers : []).filter(function (q) { return q && String(q.a || '').trim(); });
          qa.forEach(function (q) { md += '\n**' + String(q.q || '').trim() + '**\n' + String(q.a).trim() + '\n'; });
          var st = plain(x.note_html); if (st) md += '\n**The story**\n\n' + st + '\n';
        });
      });

      /* priority: the four quadrants, then what was closed */
      if (pri.length) {
        var PQ = { q1: 'Q1 · Do (urgent and important)', q2: 'Q2 · Decide (important, not urgent)', q3: 'Q3 · Delegate (urgent, not important)', q4: 'Q4 · Park (not as of now)' };
        var PO = { done: 'completed', delegated: 'delegated', deleted: 'cancelled' };
        md += '\n---\n\n# My Priority\n';
        ['q1', 'q2', 'q3', 'q4'].forEach(function (k) {
          var l = pri.filter(function (t) { return (t.status || 'open') === 'open' && (t.quadrant || 'q2') === k; }); if (!l.length) return;
          md += '\n## ' + PQ[k] + '\n'; l.forEach(function (t) { md += '- ' + (t.title || '') + (t.note ? ' — ' + t.note : '') + '\n'; }); });
        var cl = pri.filter(function (t) { return (t.status || 'open') !== 'open'; }).sort(function (a, b) { return String(b.closed_on || '').localeCompare(String(a.closed_on || '')); });
        if (cl.length) { md += '\n## Closed\n';
          cl.forEach(function (t) { md += '- ' + (t.title || '') + ' — ' + (PO[t.status] || t.status) + (t.delegated_to ? ' to ' + t.delegated_to : '') + (t.closed_on ? ', ' + day(t.closed_on) : '') + (t.outcome_note ? ' — ' + t.outcome_note : '') + '\n'; }); }
      }

      /* the explore list: places by city, each with its visits */
      if (places.length) {
        var PK = { eat: 'Restaurant', pub: 'Pub & bar', stay: 'Stay', see: 'Sight', event: 'Event' }, PS = { not_yet: 'Not yet', been: 'Been', keeper: 'Keeper' };
        var byCity = {}; places.forEach(function (p) { var c = String(p.city || '').trim() || 'Elsewhere'; (byCity[c] = byCity[c] || []).push(p); });
        md += '\n---\n\n# My Explore List\n';
        Object.keys(byCity).sort().forEach(function (c) {
          md += '\n## ' + c + '\n';
          byCity[c].forEach(function (p) {
            md += '- **' + (p.name || '') + '** — ' + (PK[p.kind] || p.kind || '') + ' · ' + (PS[p.status || 'not_yet'] || p.status) + (p.fave ? ' · ★ ' + p.fave : '') + (p.note ? ' — ' + p.note : '') + (p.map_url ? ' — ' + p.map_url : '') + '\n';
            visits.filter(function (v) { return String(v.place_id) === String(p.id); }).sort(function (a, b) { return String(b.on_date || '').localeCompare(String(a.on_date || '')); })
              .forEach(function (v) { md += '  - ' + day(v.on_date) + (v.until_date ? ' to ' + day(v.until_date) : '') + (v.line ? ' — ' + v.line : '') + (v.good ? ' · ★ ' + v.good : '') + (v.who ? ' · with ' + v.who : '') + (v.note ? ' — ' + v.note : '') + '\n'; });
          });
        });
      }

      /* My Mind: every knot - what it is, where it stands, and every answer written at its desk.
         (My Why's own export prints each answer under the full question it was asked; here the words are kept under short labels.) */
      if (knots.length) {
        var MD_ = { anx: 'Anxiety', ins: 'Insecurity', obs: 'Obstacle', cha: 'Challenge', loss: 'Loss', over: 'Overload', conf: 'Conflict', dil: 'Dilemma', gen: 'Something else' };
        var flat = function (v, depth) { if (v == null || v === '' || depth > 4) return [];
          if (typeof v === 'string' || typeof v === 'number') return [String(v)];
          if (typeof v === 'boolean') return v ? ['yes'] : [];
          if (Array.isArray(v)) { var o = []; v.forEach(function (x) { var f = flat(x, depth + 1); if (f.length) o.push(f.join(' · ')); }); return o; }
          var out = []; Object.keys(v).forEach(function (k) { var f = flat(v[k], depth + 1); if (f.length) out.push(k.replace(/_/g, ' ') + ': ' + f.join('; ')); }); return out; };
        md += '\n---\n\n# My Mind\n';
        knots.slice().sort(function (a, b) { return String(b.opened_on || b.created_at || '').localeCompare(String(a.opened_on || a.created_at || '')); }).forEach(function (k) {
          var dk = k.desk; if (typeof dk === 'string') { try { dk = JSON.parse(dk); } catch (e) { dk = {}; } } dk = dk || {};
          md += '\n## ' + (k.title || '(untitled)') + '\n_' + (MD_[k.door] || k.door || '') + (k.door2 ? ' + ' + (MD_[k.door2] || k.door2) : '') + (k.opened_on ? ' · opened ' + day(k.opened_on) : '')
            + ' · ' + (k.status === 'settled' ? 'settled ' + day(k.settled_on) + (k.outcome ? ' (' + k.outcome + ')' : '') : dk.carry ? 'living with it' : 'open') + (k.reopened ? ' · reopened ' + k.reopened + ' times' : '') + '_\n';
          if (k.next_step) md += '\n**The next step:** ' + k.next_step + (k.next_by ? ' (by ' + day(k.next_by) + ')' : '') + '\n';
          if (k.settled_line) md += '\n**What I take from it:** ' + k.settled_line + '\n';
          var fl = flat(dk, 0); if (fl.length) { md += '\n**At the desk**\n'; fl.forEach(function (l) { md += '- ' + l + '\n'; }); }
          var hp = k.helped; if (typeof hp === 'string') { try { hp = JSON.parse(hp); } catch (e) { hp = []; } }
          var hl = flat(hp, 0); if (hl.length) { md += '\n**What helped**\n'; hl.forEach(function (l) { md += '- ' + l + '\n'; }); }
        });
      }

      /* Think it through: each question as an outline, with its answer */
      var thinks = wips.filter(function (n) { return n.scope === 'think'; });
      if (thinks.length) {
        var TY = { why: 'WHY?', whatif: 'WHAT IF?', fact: 'I KNOW', option: 'OPTION', decide: 'YES / NO?', answer: 'ANSWER' };
        md += '\n---\n\n# Think it through\n';
        thinks.forEach(function (n) { var j = null; try { j = JSON.parse(n.body || ''); } catch (e) {} if (!j || !j.tree) return;
          md += '\n## ' + (j.tree.text || 'Untitled question') + '\n_' + (j.closed ? 'closed ' + (j.closed.on || '') : 'still thinking') + '_\n\n';
          (function w(x, dp) { if (x.type !== 'q' && dp > 0) md += new Array(dp).join('  ') + '- ' + (x.branch ? x.branch + ' · ' : '') + (TY[x.type] ? TY[x.type] + ' ' : '') + (x.text || '') + (x.clear ? ' ✓' : '') + '\n';
            (x.kids || []).forEach(function (c) { w(c, dp + 1); }); })(j.tree, 0);
          var f = j.final || {};
          if (f.text) md += '\n**My answer:** ' + f.text + '\n';
          if (f.step) md += '**First step:** ' + f.step + '\n';
          if (f.when) md += '**Look again on:** ' + f.when + '\n';
        });
      }
      /* the whiteboard and the thinking boards (notes pinned to a page) */
      var boards = wips.filter(function (n) { return n.scope !== 'think' && (String(n.heading || '').trim() || String(n.body || '').trim()); });
      if (boards.length) {
        md += '\n---\n\n# Whiteboard and thinking boards\n';
        boards.forEach(function (n) { md += '\n- ' + (n.scope ? '_(' + String(n.scope).split(':')[0] + ' board)_ ' : '') + (n.heading ? '**' + n.heading + '** ' : '') + String(n.body || '').replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim() + '\n'; });
      }

      /* AUD-3 (B4, 7 Dec 2026): Minds I follow share the Circle's table. They get their own chapter, written out in full -
         before this they showed under My Circle with one line each. */
      var mindRows = [], isMind = function (p) { if (p.band === 'minds') return true; try { return (JSON.parse(p.page || 'null') || {}).kind === 'mind'; } catch (e) { return false; } };
      circle = circle.filter(function (p) { if (isMind(p)) { mindRows.push(p); return false; } return true; });
      if (mindRows.length) {
        var MP = [['why', 'Why I admire them'], ['ask', 'If we ever met'], ['liked', 'What I liked most'], ['learn', 'What I\u2019ve learned from them'], ['words', 'In their words'], ['people', 'Their people']];
        md += '\n---\n\n# Minds I follow\n';
        mindRows.forEach(function (p) {
          var g = {}; try { g = JSON.parse(p.page || '{}') || {}; } catch (e) {}
          md += '\n## ' + (p.name || '(mind)') + '\n';
          var bits = []; if (g.role) bits.push(g.role); if (g.since) bits.push('following since ' + g.since);
          if (bits.length) md += bits.join(' \u00B7 ') + '\n';
          if (p.note) md += '_' + p.note + '_\n';
          (g.handles || []).forEach(function (h) { md += '- ' + (h.p || 'link') + ': ' + (h.h || '') + '\n'; });
          MP.forEach(function (x) {
            var l = Array.isArray(g[x[0]]) ? g[x[0]] : []; if (!l.length) return;
            md += '\n### ' + x[1] + '\n';
            l.forEach(function (i) {
              md += x[0] === 'liked' ? '- ' + (i.t || '') + (i.url ? ' \u2014 ' + i.url : '') + (i.note ? ' \u2014 ' + i.note : '') + '\n'
                : x[0] === 'people' ? '- ' + (i.n || '') + (i.r ? ' (' + i.r + ')' : '') + (i.note ? ' \u2014 ' + i.note : '') + '\n'
                : x[0] === 'words' ? '- \u201C' + (i.t || '') + '\u201D' + (i.about ? ' \u2014 on ' + i.about : '') + '\n'
                : '- ' + (i.t || '') + (i.from ? ' (from ' + i.from + ')' : '') + '\n';
            });
          });
          var ln = toMarkdown(g.note_html || ''); if (ln) md += '\n### The long note\n\n' + ln + '\n';
        });
      }

      md += '\n---\n\n# My Circle\n';
      circle.forEach(function (p) {
        var pg = null; try { pg = JSON.parse(p.page || 'null'); } catch (e) {}
        var hasPage = pg && (String(pg.essay || '').trim() || (pg.moments || []).length);
        if (!hasPage && !(p.note || '').trim()) return;
        md += '\n## ' + (p.name || '(person)') + '\n';
        if (p.note) md += '_' + p.note + '_\n';
        if (hasPage) {
          var body = toMarkdown(pg.essay);
          if (body) md += '\n' + body + '\n';
          (pg.moments || []).forEach(function (m) {
            md += '- ' + (m.y ? m.y + ' \u2014 ' : '') + (m.t || '') + '\n';
          });
        }
      });
      _dl(mdName, md, 'text/markdown;charset=utf-8');

      /* ---- 3) the note for the worst day ---- */
      _dl('READ-ME-FIRST.txt', _readme(d(new Date().toISOString()), jsonName, mdName), 'text/plain;charset=utf-8');

      if (problems.length) alert('Export finished, but some tables had problems:\n' + problems.join('\n') + '\nThe .json lists these under export_warnings.');
    });
  }
  /* ---------- toolbar definition ---------- */
  var SVG = 'fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"';
  var ICONS = {
    photo: '<svg viewBox="0 0 24 24" ' + SVG + '><path d="M4 8.5A2.5 2.5 0 0 1 6.5 6h1l1.2-1.6A1.5 1.5 0 0 1 9.9 3.8h4.2a1.5 1.5 0 0 1 1.2.6L16.5 6h1A2.5 2.5 0 0 1 20 8.5v8A2.5 2.5 0 0 1 17.5 19h-11A2.5 2.5 0 0 1 4 16.5z"/><circle cx="12" cy="12.5" r="3.4"/></svg>',
    video: '<svg viewBox="0 0 24 24" ' + SVG + '><rect x="3.5" y="5" width="17" height="14" rx="3.5"/><path d="M10.2 9.2l4.6 2.8-4.6 2.8z"/></svg>',
    strike: '<svg viewBox="0 0 24 24" ' + SVG + '><path d="M17 6.5c-.8-1.5-2.6-2.5-5-2.5-2.9 0-5 1.5-5 3.7 0 1.5 1 2.6 3 3.3"/><path d="M7 17.5c.8 1.5 2.6 2.5 5 2.5 2.9 0 5-1.5 5-3.7 0-1.5-1-2.6-3-3.3"/><path d="M4 12h16"/></svg>',
    clearfmt: '<svg viewBox="0 0 24 24" ' + SVG + '><path d="M4 6V4h12v2"/><path d="M10 4v14"/><path d="M7 18h6"/><path d="m16.5 13.5 5 5"/><path d="m21.5 13.5-5 5"/></svg>',
    undo: '<svg viewBox="0 0 24 24" ' + SVG + '><path d="M9 14L4 9l5-5"/><path d="M4 9h10a6 6 0 0 1 0 12h-3"/></svg>',
    redo: '<svg viewBox="0 0 24 24" ' + SVG + '><path d="M15 14l5-5-5-5"/><path d="M20 9H10a6 6 0 0 0 0 12h3"/></svg>',
    bold: '<b style="font-weight:800">B</b>',
    italic: '<i style="font-family:Georgia,serif">I</i>',
    under: '<span style="text-decoration:underline">U</span>',
    tcol: '<span style="font-weight:800;border-bottom:3px solid #c2415c;line-height:1">A</span>',
    hcol: '<span style="font-weight:800;background:#fdf3c9;padding:0 3px;border-radius:3px">A</span>',
    head: '<span style="font-weight:700">H</span>',
    quote: '<svg viewBox="0 0 24 24" ' + SVG + '><path d="M6 17h3l2-4V7H5v6h3zM14 17h3l2-4V7h-6v6h3z"/></svg>',
    ul: '<svg viewBox="0 0 24 24" ' + SVG + '><line x1="9" y1="6" x2="20" y2="6"/><line x1="9" y1="12" x2="20" y2="12"/><line x1="9" y1="18" x2="20" y2="18"/><circle cx="4.5" cy="6" r="1.2" fill="currentColor" stroke="none"/><circle cx="4.5" cy="12" r="1.2" fill="currentColor" stroke="none"/><circle cx="4.5" cy="18" r="1.2" fill="currentColor" stroke="none"/></svg>',
    ol: '<svg viewBox="0 0 24 24" ' + SVG + '><line x1="10" y1="6" x2="20" y2="6"/><line x1="10" y1="12" x2="20" y2="12"/><line x1="10" y1="18" x2="20" y2="18"/><text x="2" y="8" font-size="7" fill="currentColor" stroke="none" font-family="monospace">1</text><text x="2" y="14.5" font-size="7" fill="currentColor" stroke="none" font-family="monospace">2</text><text x="2" y="21" font-size="7" fill="currentColor" stroke="none" font-family="monospace">3</text></svg>',
    check: '<svg viewBox="0 0 24 24" ' + SVG + '><rect x="3" y="4" width="7" height="7" rx="1.5"/><path d="M4.5 7.5l1.5 1.5 2.5-3"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><line x1="13" y1="7.5" x2="21" y2="7.5"/><line x1="13" y1="17.5" x2="21" y2="17.5"/></svg>',
    link: '<svg viewBox="0 0 24 24" ' + SVG + '><path d="M10 13a5 5 0 0 0 7 0l3-3a5 5 0 0 0-7-7l-1 1"/><path d="M14 11a5 5 0 0 0-7 0l-3 3a5 5 0 0 0 7 7l1-1"/></svg>',
    hr: '<svg viewBox="0 0 24 24" ' + SVG + '><line x1="3" y1="12" x2="21" y2="12"/><circle cx="12" cy="7" r="0.9" fill="currentColor" stroke="none"/><circle cx="12" cy="17" r="0.9" fill="currentColor" stroke="none"/></svg>'
  };

  /* ---------- mount ---------- */
  function mount(opts) {
    injectStyles();
    buildDialogs();
    var editor = opts.editor, reader = opts.reader || null, toolbar = opts.toolbar;
    var onChange = opts.onChange || function () {};
    var savedRange = null;

    editor.classList.add('nk-content');
    if (reader) reader.classList.add('nk-content');
    toolbar.classList.add('nk-toolbar');

    /* toolbar DOM */
    toolbar.innerHTML =
      btn('act', 'undo', '', 'Undo', ICONS.undo) +
      btn('act', 'redo', '', 'Redo', ICONS.redo) +
      '<span class="nk-sep"></span>' +
      btn('cmd', 'bold', '', 'Bold', ICONS.bold) +
      btn('cmd', 'italic', '', 'Italic', ICONS.italic) +
      btn('cmd', 'underline', '', 'Underline', ICONS.under) +
      btn('cmd', 'strikeThrough', '', 'Strikethrough', ICONS.strike) +
      '<span class="nk-sep"></span>' +
      btn('pop', 'text', '', 'Text colour', ICONS.tcol) +
      btn('pop', 'high', '', 'Highlight', ICONS.hcol) +
      btn('act', 'clearfmt', '', 'Clear formatting (keeps the words)', ICONS.clearfmt) +
      '<span class="nk-sep"></span>' +
      btn('cmd', 'formatBlock', 'h3', 'Heading', ICONS.head) +
      btn('cmd', 'formatBlock', 'blockquote', 'Quote', ICONS.quote) +
      btn('cmd', 'insertUnorderedList', '', 'Bullet list', ICONS.ul) +
      btn('cmd', 'insertOrderedList', '', 'Numbered list', ICONS.ol) +
      btn('act', 'check', '', 'Checklist', ICONS.check) +
      '<span class="nk-sep"></span>' +
      btn('act', 'link', '', 'Link', ICONS.link) +
      btn('act', 'photos', '', 'Picture - a print lands at your cursor', ICONS.photo) +
      btn('act', 'video', '', 'Video link - plays at your cursor', ICONS.video) +
      btn('act', 'hr', '', 'Divider', ICONS.hr) +
      '<div class="nk-pop hidden" data-nk-swpop="text"></div>' +
      '<div class="nk-pop hidden" data-nk-swpop="high"></div>';
    function btn(kind, name, val, title, icon) {
      return '<button type="button" class="nk-b" data-nk-' + kind + '="' + name + '"' +
             (val ? ' data-nk-val="' + val + '"' : '') + ' title="' + title + '">' + icon + '</button>';
    }
    var popText = toolbar.querySelector('[data-nk-swpop="text"]');
    var popHigh = toolbar.querySelector('[data-nk-swpop="high"]');
    function swatches(list, kind, node) {
      node.innerHTML = list.map(function (s) {
        return '<button type="button" class="nk-sw' + (s.css ? '' : ' none') + '" data-k="' + s.key + '"' +
          (s.css ? ' style="background:' + s.css + (kind === 'text' ? ';color:#fff' : ';color:#3a4560') + '"' : '') +
          '>' + (s.css ? (kind === 'text' ? 'A' : '') : '\u2715') + '</button>';
      }).join('');
    }
    swatches(TEXT_SW, 'text', popText);
    swatches(HIGH_SW, 'high', popHigh);
    function closePops() { popText.classList.add('hidden'); popHigh.classList.add('hidden'); }


    /* ---- snapshot undo/redo (Option B, decided Jul 2026) ----
       The browser's native undo (execCommand('undo')) is corrupted by our own
       DOM rewrites (colour classes, sanitised paste, checklists), so the module
       keeps its OWN history: a snapshot per ~800ms pause, capped at 50, plus
       one immediately before every programmatic change. Reliable regardless of
       how the content changed. Per-open only — survival across closes is the
       job of version history, not undo. */
    var undoStack = [], redoStack = [], lastVal = null, snapTimer = null;
    var HIST_MAX = 50;
    function curHtml() { return editor.innerHTML.replace(/ ?nk-img-sel/g, ''); }
    function recordNow() {
      clearTimeout(snapTimer); snapTimer = null;
      var cur = curHtml();
      if (lastVal === null) { lastVal = cur; histBtns(); return; }
      if (cur === lastVal) return;
      undoStack.push(lastVal);
      if (undoStack.length > HIST_MAX) undoStack.shift();
      redoStack.length = 0;
      lastVal = cur;
      histBtns();
    }
    function noteChanged() {
      clearTimeout(snapTimer);
      snapTimer = setTimeout(recordNow, 800);
      onChange();
    }
    function restore(html) {
      editor.innerHTML = html;
      var r = document.createRange(); r.selectNodeContents(editor); r.collapse(false);
      var s = window.getSelection(); s.removeAllRanges(); s.addRange(r);
      onChange(); histBtns();
    }
    function doUndo() {
      recordNow();
      if (!undoStack.length) return;
      redoStack.push(lastVal);
      lastVal = undoStack.pop();
      restore(lastVal);
    }
    function doRedo() {
      recordNow();
      if (!redoStack.length) return;
      undoStack.push(lastVal);
      lastVal = redoStack.pop();
      restore(lastVal);
    }
    function histBtns() {
      var u = toolbar.querySelector('[data-nk-act="undo"]');
      var r2 = toolbar.querySelector('[data-nk-act="redo"]');
      if (u) { u.classList.toggle('can', undoStack.length > 0); u.classList.toggle('off', !undoStack.length); }
      if (r2) { r2.classList.toggle('can', redoStack.length > 0); r2.classList.toggle('off', !redoStack.length); }
    }
    /* Content is swapped in by the page while the editor is unfocused (opening a
       different note). Detect that on focus and start a fresh history. */
    editor.addEventListener('focus', function () {
      var cur = curHtml();
      if (lastVal === null || cur !== lastVal) {
        undoStack = []; redoStack = []; lastVal = cur; histBtns();
      }
    });
    editor.addEventListener('keydown', function (e) {
      var mod = e.ctrlKey || e.metaKey;
      if (!mod) return;
      var k = (e.key || '').toLowerCase();
      if (k === 'z' && !e.shiftKey) { e.preventDefault(); doUndo(); }
      else if (k === 'z' || k === 'y') { e.preventDefault(); doRedo(); }
    });

    /* selection keeping */
    function saveRange() {
      var s = window.getSelection();
      if (s && s.rangeCount && editor.contains(s.anchorNode)) savedRange = s.getRangeAt(0).cloneRange();
    }
    function restoreRange() {
      var s = window.getSelection();
      if (s && s.rangeCount && editor.contains(s.getRangeAt(0).commonAncestorContainer)) return true; // live selection wins
      if (savedRange && editor.contains(savedRange.commonAncestorContainer)) {
        s.removeAllRanges(); s.addRange(savedRange); return true;
      }
      // No caret anywhere in this note. Silently formatting the end of the
      // note is worse than doing nothing — that is the phantom bold.
      return false;
    }
    function exec(cmd, val) { try { document.execCommand(cmd, false, val == null ? null : val); } catch (e) {} }

    /* colour normalisation: inline styles -> class names */
    function rgbToHex(v) {
      var m = String(v || '').match(/rgba?\((\d+)[,\s]+(\d+)[,\s]+(\d+)/i);
      if (!m) return String(v || '').toLowerCase();
      return '#' + [1, 2, 3].map(function (i) { return (+m[i]).toString(16).padStart(2, '0'); }).join('');
    }
    function normalizeColours() {
      var map = {};
      TEXT_SW.forEach(function (s) { if (s.css) map['c' + s.css] = 'tc-' + s.key; });
      HIGH_SW.forEach(function (s) { if (s.css) map['b' + s.css] = 'hl-' + s.key; });
      editor.querySelectorAll('font[color], [style*="color"]').forEach(function (node) {
        var fc = rgbToHex(node.style && node.style.color ? node.style.color : (node.getAttribute('color') || ''));
        var bc = rgbToHex(node.style && node.style.backgroundColor ? node.style.backgroundColor : '');
        var tcCls = map['c' + fc], hlCls = map['b' + bc];
        var classes = (node.getAttribute('class') || '').split(/\s+/).filter(function (c) { return CLASS_OK.test(c); });
        if (tcCls) { classes = classes.filter(function (c) { return c.indexOf('tc-') !== 0; }); classes.push(tcCls); }
        if (hlCls) { classes = classes.filter(function (c) { return c.indexOf('hl-') !== 0; }); classes.push(hlCls); }
        var span = document.createElement('span');
        while (node.firstChild) span.appendChild(node.firstChild);
        if (classes.length) { span.setAttribute('class', classes.join(' ')); node.parentNode.replaceChild(span, node); }
        else {
          var frag = document.createDocumentFragment();
          while (span.firstChild) frag.appendChild(span.firstChild);
          node.parentNode.replaceChild(frag, node);
        }
      });
    }
    function stripColourClasses(prefix) {
      var sel = window.getSelection(); if (!sel || !sel.rangeCount) return;
      editor.querySelectorAll('span[class]').forEach(function (sp) {
        if (!sel.containsNode(sp, true)) return;
        var keep = (sp.getAttribute('class') || '').split(/\s+/).filter(function (c) { return c && c.indexOf(prefix) !== 0; });
        if (keep.length) sp.setAttribute('class', keep.join(' '));
        else {
          var frag = document.createDocumentFragment();
          while (sp.firstChild) frag.appendChild(sp.firstChild);
          sp.parentNode.replaceChild(frag, sp);
        }
      });
    }
    function applySwatch(kind, key) {
      editor.focus(); if (!restoreRange()) return;
      var list = kind === 'text' ? TEXT_SW : HIGH_SW;
      var sw = null;
      list.forEach(function (s) { if (s.key === key) sw = s; });
      recordNow();
      if (!sw || !sw.css) stripColourClasses(kind === 'text' ? 'tc-' : 'hl-');
      else {
        exec('styleWithCSS', true);
        exec(kind === 'text' ? 'foreColor' : 'hiliteColor', sw.css);
        normalizeColours();
      }
      closePops(); noteChanged();
    }
    [[popText, 'text'], [popHigh, 'high']].forEach(function (pair) {
      pair[0].addEventListener('mousedown', function (e) { e.preventDefault(); });
      pair[0].addEventListener('click', function (e) {
        var b = e.target.closest('.nk-sw'); if (b) applySwatch(pair[1], b.dataset.k);
      });
    });
    document.addEventListener('click', function (e) {
      if (!e.target.closest('[data-nk-pop]') && !e.target.closest('.nk-pop')) closePops();
    });

    /* Which block tag the caret actually sits in — the DOM is the truth, and it
       reads the same in every browser. */
    function curBlock() {
      var s = window.getSelection();
      if (!s || !s.rangeCount) return '';
      var n = s.getRangeAt(0).startContainer;
      if (n.nodeType === 3) n = n.parentNode;
      while (n && n !== editor) {
        var t = (n.tagName || '').toLowerCase();
        if (t === 'h1' || t === 'h2' || t === 'h3' || t === 'h4' ||
            t === 'blockquote' || t === 'p' || t === 'pre' || t === 'li') return t;
        n = n.parentNode;
      }
      return '';
    }

    /* toolbar state */
    function refresh() {
      toolbar.querySelectorAll('.nk-b[data-nk-cmd]').forEach(function (b) {
        var active = false;
        try {
          if (b.dataset.nkCmd === 'formatBlock') {
            active = curBlock() === (b.dataset.nkVal || '').toLowerCase();
          } else active = document.queryCommandState(b.dataset.nkCmd);
        } catch (e) {}
        b.classList.toggle('on', active);
      });
    }

    /* toolbar clicks */
    toolbar.addEventListener('mousedown', function (e) { if (e.target.closest('.nk-b')) e.preventDefault(); });
    toolbar.addEventListener('click', function (e) {
      var b = e.target.closest('.nk-b'); if (!b) return;
      var act = b.dataset.nkAct, pop = b.dataset.nkPop, cmd = b.dataset.nkCmd;
      if (act === 'photos') {
        if (!window.MyAlbum) { alert('The album is not loaded \u2014 attachments.js is missing from the site. Upload it beside note-editor.js and refresh.'); return; }
        window.dispatchEvent(new CustomEvent('myday-photo')); return;
      }
      if (act === 'video') {
        if (!window.MyAlbum) { alert('The album is not loaded \u2014 attachments.js is missing from the site. Upload it beside note-editor.js and refresh.'); return; }
        window.dispatchEvent(new CustomEvent('myday-video')); return;
      }
      if (act === 'link') { activeInst = inst; saveRange(); openLink(); return; }
      if (act === 'check') { insertChecklist(); return; }
      if (act === 'clearfmt') {
        editor.focus(); if (!restoreRange()) return;
        var s = window.getSelection();
        if (!s || !s.rangeCount || s.isCollapsed) return;   // needs a selection; no surprises
        recordNow();                                        // one Undo brings it all back
        exec('removeFormat');                               // bold/italic/underline etc.
        stripColourClasses('tc-');                          // our text colours
        stripColourClasses('hl-');                          // our highlights
        noteChanged();
        return;
      }
      if (act === 'undo') { doUndo(); return; }
      if (act === 'redo') { doRedo(); return; }
      if (act === 'hr') {
        editor.focus();
        if (!restoreRange()) return;
        recordNow(); exec('insertHTML', '<hr><p><br></p>'); noteChanged(); return;
      }
      if (pop) {
        saveRange();
        var want = pop === 'text' ? popText : popHigh;
        var other = pop === 'text' ? popHigh : popText;
        other.classList.add('hidden'); want.classList.toggle('hidden');
        return;
      }
      if (!cmd) return;
      editor.focus();
      if (!restoreRange()) { refresh(); return; }   // no caret: do nothing
      recordNow();
      if (cmd === 'formatBlock') {
        // Tapping the same block again returns it to a paragraph.
        var want = (b.dataset.nkVal || '').toLowerCase();
        exec('formatBlock', curBlock() === want ? 'p' : want);
      } else exec(cmd);
      refresh(); noteChanged();
    });

    /* dialogs (per-instance open + insert) */
    function openLink() {
      var sel = window.getSelection();
      var a = sel && sel.anchorNode && sel.anchorNode.parentElement ? sel.anchorNode.parentElement.closest('a') : null;
      dlg.linkUrl.value = a ? (a.getAttribute('href') || '') : '';
      dlg.linkRemove.classList.toggle('hidden', !a);
      dlg.linkOk.textContent = a ? 'Update' : 'Add';
      dlg.linkErr.classList.add('hidden');
      dlg.link.classList.remove('hidden');
      setTimeout(function () { dlg.linkUrl.focus(); }, 30);
    }

    /* checklist */
    function insertChecklist() {
      editor.focus(); if (!restoreRange()) return;
      recordNow();
      exec('insertHTML', '<ul class="fr-check"><li><span class="fr-cb" contenteditable="false"></span>&nbsp;</li></ul><p><br></p>');
      noteChanged();
    }
    /* tap-to-select images: shows a Remove button; Backspace also works because
       the image becomes the actual selection */
    editor.addEventListener('click', function (e) {
      var img = e.target.closest('img');
      if (img && editor.contains(img)) {
        e.preventDefault();
        dlg.hideImgDel();
        img.classList.add('nk-img-sel');
        dlg._selImg = img;
        dlg._selOwner = inst;
        var r = document.createRange();
        r.selectNode(img);
        var s = window.getSelection(); s.removeAllRanges(); s.addRange(r);
        var rect = img.getBoundingClientRect();
        dlg.imgDel.style.top = Math.max(8, rect.top + 8) + 'px';
        dlg.imgDel.style.left = Math.max(8, rect.right - 130) + 'px';
        dlg.imgDel.classList.add('show');
        return;
      }
      dlg.hideImgDel();
    });
    editor.addEventListener('input', function () { dlg.hideImgDel(); });

    editor.addEventListener('click', function (e) {
      var cb = e.target.closest('.fr-cb'); if (!cb) return;
      e.preventDefault(); e.stopPropagation();
      var li = cb.closest('li'); if (li) { recordNow(); li.classList.toggle('done'); noteChanged(); }
    });
    if (reader) reader.addEventListener('click', function (e) {
      var cb = e.target.closest('.fr-cb'); if (!cb) return;
      e.preventDefault(); e.stopPropagation();
      var li = cb.closest('li'); if (!li) return;
      li.classList.toggle('done');
      if (opts.onReaderChange) opts.onReaderChange(sanitize(reader.innerHTML));
    });

    /* paste: arrives sanitised */
    editor.addEventListener('paste', function (e) {
      var cb = e.clipboardData || window.clipboardData; if (!cb) return;
      e.preventDefault();
      var html = cb.getData('text/html');
      var text = cb.getData('text/plain');
      var out = html ? sanitize(html)
                     : esc(text || '').replace(/\n{2,}/g, '</p><p>').replace(/\n/g, '<br>');
      recordNow();
      exec('insertHTML', out);
      noteChanged();
    });

    editor.addEventListener('input', noteChanged);
    editor.addEventListener('keyup', refresh);
    editor.addEventListener('mouseup', refresh);
    editor.addEventListener('blur', saveRange);

    var inst = {
      onImgRemoved: function () { noteChanged(); },
      recordNow: recordNow,
      refresh: refresh,
      focusEnd: function () {
        editor.focus();
        var r = document.createRange(); r.selectNodeContents(editor); r.collapse(false);
        var s = window.getSelection(); s.removeAllRanges(); s.addRange(r);
      },
      insertHTML: function (html) { editor.focus(); if (!restoreRange()) return; recordNow(); exec('insertHTML', html); noteChanged(); },
      applyLink: function (url) {
        editor.focus(); if (!restoreRange()) return;
        var sel = window.getSelection();
        recordNow();
        if (sel && sel.isCollapsed) exec('insertHTML', '<a href="' + url.replace(/"/g, '&quot;') + '">' + esc(url) + '</a>');
        else exec('createLink', url);
        noteChanged();
      },
      removeLink: function () { editor.focus(); if (!restoreRange()) return; recordNow(); exec('unlink'); noteChanged(); },
      closePopovers: closePops
    };
    return inst;
  }

  window.NoteEditor = {
    version: '2.3',
    versions: versions,
    openHistory: openHistory,
    openPrint: openPrint,
    guard: guard,
    casSave: casSave,
    resolveConflict: resolveConflict,
    exportLibrary: exportLibrary,
    sanitize: sanitize,
    toHtml: toHtml,
    toPlain: toPlain,
    toMarkdown: toMarkdown,
    contentCSS: contentCSS,
    injectStyles: injectStyles,
    mount: mount
  };
})();
