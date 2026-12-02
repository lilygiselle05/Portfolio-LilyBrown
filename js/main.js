(() => {
  const html = document.documentElement;
  // An older saved copy of a page may still add the loader's previous class names; clear them.
  html.classList.remove('intro', 'intro-quick', 'intro-done');

  /* ---------- Loading screen: stays at least ~1.2s and lifts only once the page is fully ready:
     the page has loaded, the fonts are in, and every picture on the opening screen (including the
     carousel's visible slides and reel stills) has loaded and decoded. A 10s cap means a slow or
     broken image can never leave the loading screen stuck. ---------- */
  if (html.classList.contains('lb-loading')) {
    const shownAt = performance.now();
    const quick = html.classList.contains('lb-loading-quick'); // repeat load: no minimum time
    let done = false;
    const finish = () => {
      if (done) return;
      done = true;
      const wait = quick ? 0 : Math.max(0, 1200 - (performance.now() - shownAt));
      setTimeout(() => {
        // two frames so the final layout is painted underneath before the cover lifts
        // (with a timer fallback: background tabs don't draw frames)
        let lifted = false;
        const lift = () => {
          if (lifted) return;
          lifted = true;
          html.classList.add('lb-loading-done');
          setTimeout(() => html.classList.remove('lb-loading', 'lb-loading-done', 'lb-loading-quick'), quick ? 560 : 800);
        };
        requestAnimationFrame(() => requestAnimationFrame(lift));
        setTimeout(lift, 150);
      }, wait);
    };
    const settled = (img) => new Promise((resolve) => {
      const ok = () => (img.decode ? img.decode().catch(() => {}) : Promise.resolve()).then(resolve);
      if (img.complete) { ok(); return; }
      img.addEventListener('load', ok, { once: true });
      img.addEventListener('error', resolve, { once: true });
    });
    const onScreen = (el) => {
      const r = el.getBoundingClientRect();
      return r.bottom > 0 && r.top < innerHeight && r.right > 0 && r.left < innerWidth && r.width > 0;
    };
    const openingPictures = () => {
      const imgs = [...document.querySelectorAll('img[src]')]
        .filter((img) => !img.closest('.intro-screen') && (img.loading !== 'lazy' || onScreen(img)));
      // Reel stills: preload each visible video's poster so it is ready when the screen lifts
      document.querySelectorAll('video[poster]').forEach((v) => {
        if (!onScreen(v)) return;
        const still = new Image();
        still.src = v.poster;
        imgs.push(still);
      });
      return imgs.map(settled);
    };
    const pageLoaded = new Promise((resolve) => {
      if (document.readyState === 'complete') resolve();
      else window.addEventListener('load', resolve, { once: true });
    });
    // Last step: wait until nothing on the page has moved or changed size for a moment, so the
    // cover never lifts in the middle of a reflow (fonts swapping in, a carousel measuring itself).
    const layoutSettled = () => new Promise((resolve) => {
      const QUIET = 250; // ms with no movement
      let timer = setTimeout(done, QUIET);
      let ro = null; let po = null;
      function done() { if (ro) ro.disconnect(); if (po) po.disconnect(); resolve(); }
      const bump = () => { clearTimeout(timer); timer = setTimeout(done, QUIET); };
      try { po = new PerformanceObserver(bump); po.observe({ type: 'layout-shift' }); } catch (e) {}
      if ('ResizeObserver' in window) {
        ro = new ResizeObserver(bump);
        ro.observe(document.body);
        document.querySelectorAll('main > section, .nav, .intro-card, .carousel').forEach((el) => ro.observe(el));
      }
      setTimeout(done, 1500); // never wait longer than this for things to settle
    });
    pageLoaded
      .then(() => Promise.all([document.fonts ? document.fonts.ready : null, ...openingPictures()]))
      .then(layoutSettled, layoutSettled)
      .then(finish, finish);
    setTimeout(finish, quick ? 4000 : 10000);
  }

  /* ---------- Image placeholders: a soft shimmer holds each frame until its picture arrives ---------- */
  // Pictures stay hidden (no broken-image icon or alt text) until loaded, then fade in.
  const settle = (el, frame) => {
    el.classList.remove('media-pending');
    el.classList.add('media-in');
    if (frame) frame.classList.remove('media-wait');
  };
  const watchMedia = (el, frame) => {
    if (el.tagName === 'IMG' && el.getAttribute('src') && el.complete) {
      if (!el.naturalWidth) el.classList.add('media-pending'); // already failed: keep the icon hidden
      return;
    }
    el.classList.add('media-pending');
    if (frame) frame.classList.add('media-wait');
    if (el.tagName === 'VIDEO') return; // revealed by loadSlide once its poster frame has loaded
    el.addEventListener('load', () => settle(el, frame), { once: true });
    el.addEventListener('error', () => { if (frame) frame.classList.remove('media-wait'); }, { once: true });
  };
  // Only a parent that holds just the picture gets the shimmer; other images simply fade in.
  document.querySelectorAll('main img, main video[data-src]').forEach((el) => {
    const p = el.parentElement;
    watchMedia(el, p && (p.children.length === 1 || p.classList.contains('slide')) ? p : null);
  });

  /* ---------- Page transitions for browsers without built-in ones ---------- */
  if (html.classList.contains('no-vt') && !matchMedia('(prefers-reduced-motion: reduce)').matches) {
    document.addEventListener('click', (e) => {
      const a = e.target.closest('a[href]');
      if (!a || e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
      if (a.target && a.target !== '_self') return;
      const url = new URL(a.href, location.href);
      if (url.origin !== location.origin || !/\.html$/.test(url.pathname)) return;
      if (url.pathname === location.pathname) return;
      e.preventDefault();
      html.classList.add('is-leaving');
      setTimeout(() => { location.href = url.href; }, 180);
    });
    // Coming back with the Back button restores the page fully visible
    window.addEventListener('pageshow', () => html.classList.remove('is-leaving'));
  }

  /* ---------- Nav: mobile menu ---------- */
  const nav = document.querySelector('.nav');
  const toggle = document.querySelector('.nav-toggle');
  const links = document.getElementById('nav-links');

  const setMenu = (open) => {
    toggle.setAttribute('aria-expanded', String(open));
    nav.classList.toggle('is-open', open);
  };
  toggle.addEventListener('click', () => setMenu(toggle.getAttribute('aria-expanded') !== 'true'));
  links.addEventListener('click', (e) => { if (e.target.closest('a')) setMenu(false); });

  /* ---------- Nav: "My Work" dropdown ---------- */
  document.querySelectorAll('.nav-item.has-menu').forEach((item) => {
    const btn = item.querySelector('.submenu-toggle');
    const setOpen = (open) => {
      item.classList.toggle('is-open', open);
      btn.setAttribute('aria-expanded', String(open));
    };
    btn.addEventListener('click', () => setOpen(!item.classList.contains('is-open')));
    document.addEventListener('click', (e) => { if (!item.contains(e.target)) setOpen(false); });
    item.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && item.classList.contains('is-open')) { setOpen(false); btn.focus(); e.stopPropagation(); }
    });
  });
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape') setMenu(false); });

  /* ---------- Section cards: the whole card opens its page ---------- */
  document.querySelectorAll('.ecard, .xcard').forEach((card) => {
    const link = card.querySelector('a[href]');
    if (!link) return;
    card.addEventListener('click', (e) => {
      if (e.target.closest('a') || String(window.getSelection())) return;
      link.click();
    });
  });

  /* ---------- Contact: copy email ---------- */
  const copyBtn = document.querySelector('.copy-email');
  if (copyBtn) {
    const label = copyBtn.textContent;
    const mailLink = document.querySelector('a[href^="mailto:"]');
    const email = mailLink ? mailLink.getAttribute('href').replace(/^mailto:/, '') : '';
    let timer;
    copyBtn.addEventListener('click', async () => {
      let copied = false;
      try {
        await navigator.clipboard.writeText(email);
        copied = true;
      } catch (err) {
        const ta = document.createElement('textarea');
        ta.value = email;
        ta.setAttribute('readonly', '');
        ta.style.cssText = 'position:fixed;opacity:0;pointer-events:none';
        document.body.appendChild(ta);
        ta.select();
        try { copied = document.execCommand('copy'); } catch (e) { copied = false; }
        ta.remove();
      }
      // If copying is blocked, show the address so it can be copied by hand
      copyBtn.textContent = copied ? 'Copied!' : email;
      clearTimeout(timer);
      timer = setTimeout(() => { copyBtn.textContent = label; }, copied ? 2200 : 6000);
    });
  }

  /* ---------- Carousels (center slide + two on each side) ---------- */
  const reduceMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;

  // Slides start without image/video sources; they load when they come near the center.
  const loadSlide = (slide) => {
    const media = slide.querySelector('img[data-src], video[data-src]');
    if (!media) return;
    if (media.tagName === 'VIDEO') {
      if (media.dataset.poster) {
        media.poster = media.dataset.poster;
        const still = new Image();
        still.onload = still.onerror = () => settle(media, slide);
        still.src = media.dataset.poster;
      } else settle(media, slide);
      media.src = media.dataset.src;
    } else {
      media.src = media.dataset.src;
    }
    media.removeAttribute('data-src');
  };
  const mediaSrc = (slide) => {
    const m = slide.querySelector('img, video');
    return m ? (m.getAttribute('src') || m.dataset.src) : '';
  };

  const lightbox = document.getElementById('lightbox');
  const lbImg = document.getElementById('lb-img');
  const lbVideo = document.getElementById('lb-video');
  const lbTitle = document.getElementById('lb-title');
  const lbKicker = document.getElementById('lb-kicker');
  const lbTools = document.getElementById('lb-tools');
  const lbDesc = document.getElementById('lb-desc');
  const lbGoal = document.getElementById('lb-goal');
  // "Goal: ..." line under a piece's description (label in bold, text set safely)
  const setGoal = (el, goal) => {
    if (!el) return;
    el.replaceChildren();
    if (goal) {
      const label = document.createElement('b');
      label.textContent = 'Goal: ';
      el.append(label, goal);
    }
    el.hidden = !goal;
  };
  const lbCount = document.getElementById('lb-count');
  const lbLink = document.getElementById('lb-link');
  let lbCarousel = null;

  const showInLightbox = () => {
    const slide = lbCarousel.slides[lbCarousel.active];
    const isVideo = slide.classList.contains('is-video');
    lbImg.hidden = isVideo;
    lbVideo.hidden = !isVideo;
    if (isVideo) {
      const v = slide.querySelector('video');
      lbVideo.poster = v.dataset.poster || v.poster || '';
      lbVideo.src = mediaSrc(slide);
      lbVideo.play().catch(() => {});
      lbImg.removeAttribute('src');
    } else {
      lbVideo.pause();
      lbVideo.removeAttribute('src');
      lbImg.src = mediaSrc(slide);
      lbImg.alt = slide.dataset.title || '';
    }
    lbTitle.textContent = slide.dataset.title || '';
    lbDesc.textContent = slide.dataset.desc || '';
    setGoal(lbGoal, slide.dataset.goal);
    if (lbKicker) { lbKicker.textContent = slide.dataset.kicker || ''; lbKicker.hidden = !slide.dataset.kicker; }
    if (lbTools) { lbTools.textContent = slide.dataset.tools ? `Made with ${slide.dataset.tools}` : ''; lbTools.hidden = !slide.dataset.tools; }
    lbCount.textContent = lbCarousel.noun
      ? `${lbCarousel.noun} ${lbCarousel.active + 1} of ${lbCarousel.slides.length}`
      : `${lbCarousel.active + 1} / ${lbCarousel.slides.length}`;
    lbLink.hidden = !slide.dataset.link;
    if (slide.dataset.link) {
      lbLink.querySelector('a').href = slide.dataset.link;
      lbLink.querySelector('a').textContent = slide.dataset.linkLabel || 'Open';
    }
  };
  const openLightbox = (carousel) => {
    if (!lightbox) return;
    lbCarousel = carousel;
    carousel.pauseVideo();
    showInLightbox();
    if (typeof lightbox.showModal === 'function') lightbox.showModal();
  };
  // A photo stack is one carousel slide that stands for a multi-slide post. Opening it shows
  // every slide in the viewer; closing returns to the gallery where it was.
  const openStack = (cover, parent) => {
    let list = [];
    try { list = JSON.parse(cover.dataset.stack || '[]'); } catch (e) { list = []; }
    if (!list.length) { openLightbox(parent); return; }
    const noun = cover.dataset.stackNoun || 'slide';
    const items = list.map((src) => {
      const item = document.createElement('button');
      ['title', 'kicker'].forEach((k) => { if (cover.dataset[k]) item.dataset[k] = cover.dataset[k]; }); // the description stays under the gallery so the slide gets the room
      const img = document.createElement('img');
      img.dataset.src = src;
      item.appendChild(img);
      return item;
    });
    const stack = {
      slides: items,
      active: 0,
      noun: noun.charAt(0).toUpperCase() + noun.slice(1),
      go(i) { stack.active = ((i % items.length) + items.length) % items.length; },
      render() { parent.render(); },
      pauseVideo() { parent.pauseVideo(); },
    };
    // warm up the next slides so stepping through feels instant
    list.slice(1, 4).forEach((src) => { const pre = new Image(); pre.src = src; });
    openLightbox(stack);
  };
  const stepLightbox = (dir) => {
    if (!lbCarousel) return;
    lbCarousel.go(lbCarousel.active + dir);
    showInLightbox();
  };
  if (lightbox) {
    lightbox.querySelector('.lb-close').addEventListener('click', () => lightbox.close());
    lightbox.querySelector('.lb-prev').addEventListener('click', () => stepLightbox(-1));
    lightbox.querySelector('.lb-next').addEventListener('click', () => stepLightbox(1));
    let lbSwiped = false; // a swipe that ends on the backdrop must not close the viewer
    lightbox.addEventListener('click', (e) => { if (e.target === lightbox && !lbSwiped) lightbox.close(); });
    lightbox.addEventListener('keydown', (e) => {
      if (e.key === 'ArrowLeft') stepLightbox(-1);
      if (e.key === 'ArrowRight') stepLightbox(1);
    });
    // Swipe left or right in the viewer to step through (handy for photo stacks on phones)
    let lbStartX = null;
    lightbox.addEventListener('pointerdown', (e) => { lbStartX = e.target.closest('button, a, video') ? null : e.clientX; });
    lightbox.addEventListener('pointerup', (e) => {
      if (lbStartX === null) return;
      const dx = e.clientX - lbStartX;
      lbStartX = null;
      if (Math.abs(dx) > 40) { stepLightbox(dx < 0 ? 1 : -1); lbSwiped = true; setTimeout(() => { lbSwiped = false; }, 0); }
    });
    lightbox.addEventListener('pointercancel', () => { lbStartX = null; });
    lightbox.addEventListener('close', () => {
      lbVideo.pause();
      if (lbCarousel) lbCarousel.render();
    });
  }

  // Side slides are shown smaller. Frames have different widths (each keeps its piece's shape),
  // so positions are worked out from the real widths: the first neighbor tucks slightly behind
  // the center frame, and the next ones sit with a small gap.
  const SIDE_SCALE = 0.82;
  const TUCK = 0.13; // overlap between the center frame and its neighbors, as a share of the box width
  const GAP = 0.05;  // gap between side frames, same units

  document.querySelectorAll('[data-carousel]').forEach((root) => {
    const all = [...root.querySelectorAll('.slide')];
    let slides = all; // the pieces currently shown (all of them, or one client's when filtered)
    let n = slides.length;
    const caption = root.nextElementSibling && root.nextElementSibling.classList.contains('car-caption')
      ? root.nextElementSibling : null;
    const capTitle = caption && caption.querySelector('.car-title');
    const capDesc = caption && caption.querySelector('.car-desc');
    const capGoal = caption && caption.querySelector('.car-goal');
    const capKicker = caption && caption.querySelector('.car-kicker');
    const capTools = caption && caption.querySelector('.car-tools');
    const capLinkWrap = caption && caption.querySelector('.car-link');
    const capLink = capLinkWrap && capLinkWrap.querySelector('a');
    const api = { get slides() { return slides; }, active: Math.min(Number(root.dataset.start) || 0, n - 1), go, render, pauseVideo };

    // Counter ("3 / 27") and a scrolling thumbnail row to jump straight to any piece
    const meta = document.createElement('div');
    meta.className = 'car-meta';
    const count = document.createElement('p');
    count.className = 'car-count';
    const thumbs = document.createElement('div');
    thumbs.className = 'car-thumbs';
    thumbs.setAttribute('role', 'group');
    thumbs.setAttribute('aria-label', 'Jump to a piece');
    const thumbBtns = all.map((slide, i) => {
      const b = document.createElement('button');
      b.type = 'button';
      b.className = 'car-thumb';
      const ar = slide.style.getPropertyValue('--ar');
      if (ar) b.style.setProperty('--ar', ar);
      b.setAttribute('aria-label', `Show ${slide.dataset.title || `piece ${i + 1}`}`);
      const t = document.createElement('img');
      t.alt = '';
      t.dataset.src = slide.dataset.thumb || mediaSrc(slide); // loaded after the main pictures (below)
      b.appendChild(t);
      watchMedia(t, b);
      if (slide.classList.contains('is-video')) b.classList.add('is-video');
      if (slide.dataset.stack) {
        b.classList.add('is-stack');
        try { b.dataset.count = String(JSON.parse(slide.dataset.stack).length); } catch (e) {}
      }
      b.addEventListener('click', () => go(slides.indexOf(slide)));
      thumbs.appendChild(b);
      return b;
    });
    meta.append(count, thumbs);
    // Thumbnails start loading only after the page (and the slides in view) have finished,
    // so they never hold up the main pictures or the loading screen.
    const startThumbs = () => thumbBtns.forEach((b) => {
      const t = b.querySelector('img[data-src]');
      if (!t) return;
      t.src = t.dataset.src;
      t.removeAttribute('data-src');
    });
    if (document.readyState === 'complete') startThumbs();
    else window.addEventListener('load', startThumbs, { once: true });
    (caption || root).after(meta);

    function pauseVideo() {
      all.forEach((s) => { const v = s.querySelector('video'); if (v) v.pause(); });
    }

    // A hidden probe reports the box width (--w) in pixels at the current screen size
    const probe = document.createElement('span');
    probe.className = 'car-probe';
    probe.setAttribute('aria-hidden', 'true');
    root.appendChild(probe);

    // Center positions (px) for the frames up to 3 places to each side of the active one
    function layout() {
      const box = probe.offsetWidth || 300;
      const width = (i) => slides[i].offsetWidth; // border included, transform not
      const pos = { 0: 0 };
      [1, -1].forEach((dir) => {
        let prev = api.active;
        let x = 0;
        for (let k = 1; k <= 3; k++) {
          const i = (((api.active + dir * k) % n) + n) % n;
          const prevHalf = width(prev) * (k === 1 ? 1 : SIDE_SCALE) / 2;
          const half = width(i) * SIDE_SCALE / 2;
          x += prevHalf + half + (k === 1 ? -TUCK * box : GAP * box);
          pos[dir * k] = dir * x;
          prev = i;
        }
      });
      return pos;
    }

    function render() {
      const pos = layout();
      slides.forEach((slide, i) => {
        let d = i - api.active;
        if (d > n / 2) d -= n;
        if (d < -n / 2) d += n;
        const dist = Math.abs(d);
        if (dist <= 3) loadSlide(slide);
        const x = dist <= 3 ? pos[d] : Math.sign(d) * (Math.abs(pos[3]) + probe.offsetWidth);
        slide.style.setProperty('--tx', `${Math.round(x)}px`);
        slide.style.setProperty('--s', dist === 0 ? 1 : SIDE_SCALE);
        slide.style.zIndex = String(10 - dist);
        slide.classList.toggle('is-active', dist === 0);
        slide.classList.toggle('is-hidden', dist > 2);
        slide.tabIndex = dist === 0 ? 0 : -1;
        const label = slide.dataset.title || 'work sample';
        slide.setAttribute('aria-label', dist === 0 ? `View larger: ${label}` : `Show ${label}`);
        const v = slide.querySelector('video');
        if (v) {
          if (dist === 0 && !reduceMotion && !(lightbox && lightbox.open)) v.play().catch(() => {});
          else v.pause();
        }
      });
      const activeAt = all.indexOf(slides[api.active]);
      thumbBtns.forEach((b, i) => {
        b.classList.toggle('is-active', i === activeAt);
        if (i === activeAt) b.setAttribute('aria-current', 'true'); else b.removeAttribute('aria-current');
      });
      // Keep the current thumbnail in view inside the row (without scrolling the page)
      const tb = thumbBtns[activeAt];
      if (tb && thumbs.scrollWidth > thumbs.clientWidth) {
        const target = tb.offsetLeft - (thumbs.clientWidth - tb.offsetWidth) / 2;
        thumbs.scrollTo({ left: target, behavior: reduceMotion ? 'auto' : 'smooth' });
      }
      count.textContent = `${api.active + 1} / ${n}`;
      const s = slides[api.active];
      if (capTitle) capTitle.textContent = s.dataset.title || '';
      if (capDesc) capDesc.textContent = s.dataset.desc || '';
      setGoal(capGoal, s.dataset.goal);
      if (capKicker) { capKicker.textContent = s.dataset.kicker || ''; capKicker.hidden = !s.dataset.kicker; }
      if (capTools) { capTools.textContent = s.dataset.tools ? `Made with ${s.dataset.tools}` : ''; capTools.hidden = !s.dataset.tools; }
      if (capLinkWrap) {
        capLinkWrap.hidden = !(s.dataset.link || s.dataset.stack);
        if (s.dataset.stack) {
          let count = 0;
          try { count = JSON.parse(s.dataset.stack).length; } catch (e) {}
          capLink.href = `#${s.dataset.slug || ''}`;
          capLink.removeAttribute('target');
          capLink.textContent = `View all ${count} ${s.dataset.stackNoun || 'slide'}s`;
        } else if (s.dataset.link) {
          capLink.href = s.dataset.link; capLink.target = '_blank'; capLink.textContent = s.dataset.linkLabel || 'Open';
        }
      }
    }

    function go(i) {
      api.active = ((i % n) + n) % n;
      render();
    }

    if (capLink) {
      capLink.addEventListener('click', (e) => {
        const s = slides[api.active];
        if (!s || !s.dataset.stack) return;
        e.preventDefault();
        openStack(s, api);
      });
    }
    root.querySelector('.car-prev').addEventListener('click', () => go(api.active - 1));
    root.querySelector('.car-next').addEventListener('click', () => go(api.active + 1));

    let swiped = false;
    all.forEach((slide) => {
      slide.addEventListener('click', () => {
        if (swiped) return;
        const i = slides.indexOf(slide);
        if (i === api.active) { if (slide.dataset.stack) openStack(slide, api); else openLightbox(api); }
        else go(i);
      });
    });

    root.addEventListener('keydown', (e) => {
      if (e.key === 'ArrowLeft') { go(api.active - 1); e.preventDefault(); }
      if (e.key === 'ArrowRight') { go(api.active + 1); e.preventDefault(); }
    });

    // Swipe / drag
    let startX = null;
    root.addEventListener('pointerdown', (e) => { startX = e.clientX; swiped = false; });
    root.addEventListener('pointerup', (e) => {
      if (startX === null) return;
      const dx = e.clientX - startX;
      startX = null;
      if (Math.abs(dx) > 40) {
        swiped = true;
        go(api.active + (dx < 0 ? 1 : -1));
        setTimeout(() => { swiped = false; }, 0);
      }
    });
    root.addEventListener('pointercancel', () => { startX = null; });

    // Optional filter buttons: data-filter on the carousel names the slide attribute to group by
    // ("industry" reads data-industry). "All" plus one button per group; choosing one narrows the
    // carousel, its thumbnails and the full-size viewer to that group.
    const filterKey = root.dataset.filter || '';
    let filterBtns = [];
    function applyFilter(value) {
      slides = value ? all.filter((s) => s.dataset[filterKey] === value) : all;
      n = slides.length;
      all.forEach((s, i) => {
        const on = slides.includes(s);
        s.classList.toggle('is-filtered', !on);
        if (!on) { s.classList.remove('is-active'); s.tabIndex = -1; }
        thumbBtns[i].classList.toggle('is-filtered', !on);
      });
      pauseVideo();
      api.active = 0;
      filterBtns.forEach((b) => {
        const on = b.dataset.value === value;
        b.classList.toggle('is-active', on);
        b.setAttribute('aria-pressed', on ? 'true' : 'false');
      });
      root.classList.toggle('is-single', n === 1);
      render();
    }
    if (filterKey) {
      const names = [...new Set(all.map((s) => s.dataset[filterKey]).filter(Boolean))];
      if (names.length > 1) {
        // Shown as a row of "folders": each has two pieces peeking out of the top, its name and
        // how many pieces are inside. The first folder holds the full gallery.
        const bar = document.createElement('div');
        bar.className = 'car-folders';
        bar.setAttribute('role', 'group');
        bar.setAttribute('aria-label', `Browse work samples by ${filterKey}`);
        filterBtns = ['', ...names].map((value) => {
          const group = value ? all.filter((s) => s.dataset[filterKey] === value) : all;
          // two cover pieces: the first one, plus one from a different client (or group) when there is one
          const first = group[0];
          const second = group.find((s) => (value ? s.dataset.kicker !== first.dataset.kicker : s.dataset[filterKey] !== first.dataset[filterKey]))
            || group[1];
          const b = document.createElement('button');
          b.type = 'button';
          b.className = 'folder';
          b.dataset.value = value;
          const photos = document.createElement('span');
          photos.className = 'folder-photos';
          photos.setAttribute('aria-hidden', 'true');
          [first, second].filter(Boolean).forEach((s) => {
            const img = document.createElement('img');
            img.alt = '';
            img.loading = 'lazy';
            img.src = s.dataset.thumb || mediaSrc(s);
            photos.appendChild(img);
          });
          const body = document.createElement('span');
          body.className = 'folder-body';
          const name = document.createElement('span');
          name.className = 'folder-name';
          name.textContent = value || 'Full Gallery';
          const num = document.createElement('span');
          num.className = 'folder-count';
          num.textContent = `${group.length} ${group.length === 1 ? 'piece' : 'pieces'}`;
          body.append(name, num);
          b.append(photos, body);
          b.setAttribute('aria-pressed', value ? 'false' : 'true');
          if (!value) b.classList.add('is-active');
          b.addEventListener('click', () => {
            applyFilter(value);
            root.scrollIntoView({ block: 'nearest', behavior: reduceMotion ? 'auto' : 'smooth' });
          });
          bar.appendChild(b);
          return b;
        });
        root.before(bar);
      }
    }

    // Links like kme-digital.html#bfc-website-launch open that piece directly
    const openFromHash = (scroll) => {
      const id = decodeURIComponent(location.hash.slice(1));
      if (!id) return;
      const target = all.find((s) => s.dataset.slug === id);
      if (!target) return;
      if (!slides.includes(target)) applyFilter(''); // a linked piece outside the current filter
      go(slides.indexOf(target));
      if (scroll) root.scrollIntoView({ block: 'center', behavior: reduceMotion ? 'auto' : 'smooth' });
    };
    openFromHash(true);
    window.addEventListener('hashchange', () => openFromHash(true));

    // Frame sizes follow the screen width, so re-space them after a resize
    let resizeTimer;
    window.addEventListener('resize', () => {
      clearTimeout(resizeTimer);
      resizeTimer = setTimeout(render, 120);
    });

    render();
  });
})();
