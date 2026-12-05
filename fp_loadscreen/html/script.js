// FiveM Project: loading screen behavior.
// Edit config.js, patchnotes.json, and starter.json, not this file.
(function () {
    'use strict';

    const cfg = window.FP_LOADSCREEN || {};
    const root = document.documentElement;
    root.style.setProperty('--primary', cfg.primaryColor || '#ff8a1a');
    root.style.setProperty('--text', cfg.textColor || '#f6efe6');

    const nameEl = document.getElementById('server-name');
    const subEl = document.getElementById('subtitle');
    const barWrap = document.getElementById('bar-wrap');
    const bar = document.getElementById('bar');
    const percent = document.getElementById('percent');
    const tipEl = document.getElementById('tip');
    const bgImage = document.getElementById('bg-image');
    const bgVideo = document.getElementById('bg-video');
    const music = document.getElementById('music');
    const muteBtn = document.getElementById('mute');
    const notesEl = document.getElementById('notes');
    const notesScroll = document.getElementById('notes-scroll');
    const notesBody = document.getElementById('notes-body');
    const notesTitle = document.getElementById('notes-title');
    const notesDate = document.getElementById('notes-date');
    const nestImg = document.getElementById('nest');
    const nestWrap = document.getElementById('nest-wrap');

    // -------- Header, bar, media, music, QR (same features as before) --------
    nameEl.textContent = cfg.serverName || 'Rank & File'; // FiveM Project: 2026-12-01 — renamed fallback to Rank & File
    if (cfg.subtitle) {
        subEl.textContent = cfg.subtitle;
    } else {
        subEl.hidden = true;
    }

    if (cfg.showLoadingBar === false) {
        barWrap.hidden = true;
        percent.hidden = true;
    }

    if (cfg.backgroundVideo) {
        bgVideo.src = cfg.backgroundVideo;
        bgVideo.style.display = 'block';
        bgVideo.play().catch(function () {});
        document.body.classList.add('has-media');
        bgVideo.addEventListener('error', function () {
            bgVideo.style.display = 'none';
            document.body.classList.remove('has-media');
            if (cfg.backgroundImage) showImage(cfg.backgroundImage);
        });
    } else if (cfg.backgroundImage) {
        showImage(cfg.backgroundImage);
    }

    function showImage(src) {
        bgImage.style.backgroundImage = "url('" + src + "')";
        bgImage.style.display = 'block';
        document.body.classList.add('has-media');
    }

    // FiveM Project: 2026-12-01 - crossfade between several background pictures.
    // Set backgroundImages and backgroundSeconds in config.js. Two stacked layers:
    // the top layer (#bg-image-b) fades in over the bottom one (#bg-image), then the bottom copies it and the top resets.
    (function backgroundCycle() {
        const list = Array.isArray(cfg.backgroundImages) ? cfg.backgroundImages.filter(Boolean) : [];
        if (cfg.backgroundVideo || list.length === 0) return;
        showImage(list[0]);
        if (list.length === 1) return;

        const FADE_MS = 2000; // must match the transition time in style.css
        const holdMs = Math.max(3, Number(cfg.backgroundSeconds) || 9) * 1000;

        const topLayer = document.createElement('div');
        topLayer.id = 'bg-image-b';
        topLayer.className = 'bg-media';
        topLayer.style.display = 'block';
        bgImage.parentNode.insertBefore(topLayer, bgImage.nextSibling);

        // Load every picture now so the fade never waits on the network.
        list.forEach(function (src) { const img = new Image(); img.src = src; });

        let current = 0;
        function fadeToNext() {
            current = (current + 1) % list.length;
            const nextUrl = "url('" + list[current] + "')";
            topLayer.style.backgroundImage = nextUrl;
            topLayer.style.opacity = '1';                 // fades in over the old picture
            setTimeout(function () {
                bgImage.style.backgroundImage = nextUrl;  // bottom layer now shows the same picture
                topLayer.style.transition = 'none';       // hide the top layer instantly (no visible change)
                topLayer.style.opacity = '0';
                void topLayer.offsetWidth;                // let the browser apply that before turning the fade back on
                topLayer.style.transition = '';
            }, FADE_MS + 150);
        }
        setInterval(fadeToNext, holdMs + FADE_MS);
    })();

    if (cfg.music) {
        music.src = cfg.music;
        music.volume = Math.max(0, Math.min(1, Number(cfg.musicVolume) || 0.25));
        const tryPlay = function () { music.play().catch(function () {}); };
        tryPlay();
        document.addEventListener('click', tryPlay, { once: true });
        muteBtn.hidden = false;
        muteBtn.addEventListener('click', function () {
            music.muted = !music.muted;
            muteBtn.classList.toggle('is-muted', music.muted);
            muteBtn.textContent = music.muted ? '×' : '♪';
        });
        music.addEventListener('error', function () {
            muteBtn.hidden = true;
        });
    }

    const qrWrap = document.getElementById('discord-qr');
    const qrImg = document.getElementById('discord-qr-img');
    const qrLabel = document.getElementById('discord-qr-label');
    const qrUrl = document.getElementById('discord-qr-url');
    if (qrWrap) {
        if (cfg.showDiscordQR === false) {
            qrWrap.hidden = true;
            document.body.classList.add('no-discord-qr');
        } else {
            if (cfg.discordQR && qrImg) qrImg.src = cfg.discordQR;
            if (qrLabel) qrLabel.textContent = cfg.discordQRLabel || 'Scan to join our Discord';
            if (qrUrl) {
                if (cfg.discordQRUrl) qrUrl.textContent = cfg.discordQRUrl;
                else qrUrl.hidden = true;
            }
        }
    }

    const tips = Array.isArray(cfg.tips) ? cfg.tips.filter(Boolean) : [];
    let tipIndex = 0;
    if (tips.length) {
        tipEl.textContent = tips[0];
        if (tips.length > 1) {
            const every = Math.max(2, Number(cfg.tipSeconds) || 6) * 1000;
            setInterval(function () {
                tipEl.classList.add('fade');
                setTimeout(function () {
                    tipIndex = (tipIndex + 1) % tips.length;
                    tipEl.textContent = tips[tipIndex];
                    tipEl.classList.remove('fade');
                }, 450);
            }, every);
        }
    }

    function setProgress(frac) {
        const pct = Math.max(0, Math.min(1, Number(frac) || 0));
        bar.style.width = (pct * 100).toFixed(1) + '%';
        percent.textContent = Math.round(pct * 100) + '%';
    }

    window.addEventListener('message', function (e) {
        let d = e.data || {};
        if (typeof d === 'string') {
            try { d = JSON.parse(d); } catch (err) { return; }
        }
        if (!d || typeof d !== 'object') return;
        if (d.eventName === 'loadProgress' || d.eventName === 'loadprogress') {
            setProgress(d.loadFraction);
        } else if (d.eventName === 'fpLoadscreenReady' || d.ready === true) {
            onSessionReady();
        } else if (typeof d.loadFraction === 'number') {
            setProgress(d.loadFraction);
        }
    });

    // -------- Click to start (FiveM Project) --------
    // The boards stay up until the player clicks the button or presses
    // Enter / Space. Clicks on the starter tabs or patch notes do not start.
    const startBtn = document.getElementById('click-start');
    const startHint = document.getElementById('click-start-hint');
    let sessionReady = false;
    let startRequested = false;

    // Always post to this resource. GetParentResourceName() can return
    // the wrong name inside a loading-screen frame.
    function resourceName() {
        return 'fp_loadscreen';
    }

    function postStart() {
        // file: is only used for local screenshots. Do not skip http:
        // FiveM loadscreen frames are often http://nui-game-internal/.
        if (location.protocol === 'file:') return;
        var url = 'https://fp_loadscreen/fpLoadscreenStart';
        // Do not set Content-Type to application/json — that triggers a
        // CORS preflight the loadscreen origin may block, so the click
        // never reaches Lua and character select waits forever.
        try {
            fetch(url, { method: 'POST', body: '{}' }).catch(function () {});
        } catch (err) { /* ignore */ }
        try {
            var xhr = new XMLHttpRequest();
            xhr.open('POST', url, true);
            xhr.send('{}');
        } catch (err2) { /* ignore */ }
    }

    function requestStart() {
        if (startRequested || !sessionReady) return;
        startRequested = true;
        if (startBtn) {
            startBtn.disabled = true;
            startBtn.classList.add('is-starting');
        }
        postStart();
    }

    function onSessionReady() {
        if (sessionReady) return;
        sessionReady = true;
        setProgress(1);
        if (cfg.showClickToStart === false) {
            requestStart();
            return;
        }
        document.body.classList.add('is-ready');
        if (startBtn) {
            startBtn.hidden = false;
            if (cfg.clickToStartLabel) startBtn.textContent = cfg.clickToStartLabel;
            startBtn.focus();
        }
        if (startHint) {
            const hint = cfg.clickToStartHint || 'Press Enter or Space, or click the button. Take your time to read the boards.';
            startHint.textContent = hint;
            startHint.hidden = false;
        }
    }

    if (startBtn) {
        startBtn.addEventListener('click', function (ev) {
            ev.preventDefault();
            ev.stopPropagation();
            requestStart();
        });
    }

    document.addEventListener('keydown', function (ev) {
        if (!sessionReady || startRequested) return;
        if (ev.key !== 'Enter' && ev.key !== ' ') return;
        if (ev.repeat) return;
        const target = ev.target;
        if (ev.key === ' ' && target && target.closest && target.closest('.starter-tab, .starter-tabs, .starter-body, .notes, .notes-scroll, .mute')) {
            return;
        }
        ev.preventDefault();
        requestStart();
    });

    // Preview helper for local screenshots: ?preview=1 or #preview
    // Use ?preview=ready to also show the Click to start button.
    (function previewProgress() {
        const q = String(location.search || '') + String(location.hash || '');
        if (/preview=ready|preview-ready/i.test(q)) {
            setProgress(1);
            onSessionReady();
        } else if (/preview/i.test(q)) {
            setProgress(0.47);
        }
    })();

    // -------- Patch notes --------
    function esc(s) {
        return String(s)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;');
    }

    function renderNotes(data) {
        if (!data || !Array.isArray(data.groups)) {
            notesBody.innerHTML = '<p class="notes-error">No patch notes found. Edit html/patchnotes.json.</p>';
            return;
        }
        if (data.title) notesTitle.textContent = data.title;
        if (data.date) notesDate.textContent = data.date;
        else notesDate.hidden = true;

        const parts = [];
        // FiveM Project: optional intro line above the groups (welcome panel).
        if (data.intro) parts.push('<p class="notes-intro">' + esc(data.intro) + '</p>');
        data.groups.forEach(function (g) {
            if (!g || !g.heading) return;
            const items = Array.isArray(g.items) ? g.items.filter(Boolean) : [];
            if (!items.length) return;
            parts.push('<section class="notes-group"><h3>' + esc(g.heading) + '</h3><ul>');
            items.forEach(function (it) {
                parts.push('<li>' + esc(it) + '</li>');
            });
            parts.push('</ul></section>');
        });
        notesBody.innerHTML = parts.join('') || '<p class="notes-error">The patch notes file has no entries yet.</p>';
        startAutoScroll();
    }

    function loadNotes() {
        if (cfg.showPatchNotes === false) {
            if (notesEl) notesEl.hidden = true;
            return;
        }
        const file = cfg.patchNotesFile || 'patchnotes.json';
        fetch(file, { cache: 'no-store' })
            .then(function (r) {
                if (!r.ok) throw new Error('HTTP ' + r.status);
                return r.json();
            })
            .then(renderNotes)
            .catch(function () {
                notesBody.innerHTML = '<p class="notes-error">Could not load patchnotes.json. Check the file for a missing comma or quote, then restart fp_loadscreen.</p>';
            });
    }

    // Slow auto-scroll, pauses at the ends, and pauses while the player scrolls.
    function startAutoScroll() {
        if (!notesScroll) return;
        let paused = false;
        let resumeAt = 0;
        let dir = 1;
        let endHold = 3.5; // pause at the top so the first heading is readable on join
        const SPEED = 18; // pixels per second

        function bumpPause(ms) {
            paused = true;
            resumeAt = performance.now() + (ms || 2500);
        }

        notesScroll.addEventListener('wheel', function () { bumpPause(3500); }, { passive: true });
        notesScroll.addEventListener('pointerdown', function () { bumpPause(4000); });
        notesEl.addEventListener('mouseenter', function () { bumpPause(999999); });
        notesEl.addEventListener('mouseleave', function () { bumpPause(1200); });

        let last = performance.now();
        function tick(now) {
            const dt = Math.min(0.05, (now - last) / 1000);
            last = now;
            if (paused && now >= resumeAt) paused = false;
            const max = notesScroll.scrollHeight - notesScroll.clientHeight;
            if (max > 8 && !paused) {
                if (endHold > 0) {
                    endHold -= dt;
                } else {
                    notesScroll.scrollTop += dir * SPEED * dt;
                    if (notesScroll.scrollTop >= max - 1) {
                        notesScroll.scrollTop = max;
                        dir = -1;
                        endHold = 2.2;
                    } else if (notesScroll.scrollTop <= 0) {
                        notesScroll.scrollTop = 0;
                        dir = 1;
                        endHold = 2.2;
                    }
                }
            }
            requestAnimationFrame(tick);
        }
        requestAnimationFrame(tick);
    }


    // -------- New to The Nest? starter guide --------
    const starterEl = document.getElementById('starter');
    const starterTabs = document.getElementById('starter-tabs');
    const starterBody = document.getElementById('starter-body');
    const starterTitle = document.getElementById('starter-title');

    function renderStarterSection(section) {
        if (!section || !section.heading) return '';
        const parts = ['<section class="starter-section"><h3>' + esc(section.heading) + '</h3>'];
        if (Array.isArray(section.pairs) && section.pairs.length) {
            parts.push('<dl class="starter-pairs">');
            section.pairs.forEach(function (pair) {
                if (!Array.isArray(pair) || !pair[0] || !pair[1]) return;
                parts.push('<dt>' + esc(pair[0]) + '</dt><dd>' + esc(pair[1]) + '</dd>');
            });
            parts.push('</dl>');
        }
        if (Array.isArray(section.items) && section.items.length) {
            parts.push('<ul>');
            section.items.forEach(function (it) {
                if (!it) return;
                parts.push('<li>' + esc(it) + '</li>');
            });
            parts.push('</ul>');
        }
        parts.push('</section>');
        return parts.join('');
    }

    function showStarterTab(tabs, index) {
        const tab = tabs[index];
        if (!tab) return;
        const buttons = starterTabs.querySelectorAll('.starter-tab');
        for (let i = 0; i < buttons.length; i++) {
            const on = i === index;
            buttons[i].classList.toggle('is-active', on);
            buttons[i].setAttribute('aria-selected', on ? 'true' : 'false');
            buttons[i].tabIndex = on ? 0 : -1;
        }
        const sections = Array.isArray(tab.sections) ? tab.sections : [];
        const html = sections.map(renderStarterSection).join('');
        starterBody.innerHTML = html || '<p class="notes-error">This tab has no entries yet.</p>';
        starterBody.scrollTop = 0;
    }

    function renderStarter(data) {
        if (!data || !Array.isArray(data.tabs) || !data.tabs.length) {
            starterBody.innerHTML = '<p class="notes-error">No starter guide found. Edit html/starter.json.</p>';
            return;
        }
        if (data.title && starterTitle) starterTitle.textContent = data.title;
        const kicker = starterEl && starterEl.querySelector('.starter-kicker');
        if (data.kicker && kicker) kicker.textContent = data.kicker;

        const tabs = data.tabs.filter(function (t) { return t && t.label; });
        starterTabs.innerHTML = '';
        tabs.forEach(function (tab, i) {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'starter-tab' + (i === 0 ? ' is-active' : '');
            btn.setAttribute('role', 'tab');
            btn.setAttribute('aria-selected', i === 0 ? 'true' : 'false');
            btn.id = 'starter-tab-' + (tab.id || i);
            btn.textContent = tab.label;
            btn.addEventListener('click', function () { showStarterTab(tabs, i); });
            starterTabs.appendChild(btn);
        });

        starterTabs.addEventListener('keydown', function (ev) {
            const buttons = Array.prototype.slice.call(starterTabs.querySelectorAll('.starter-tab'));
            const current = buttons.indexOf(document.activeElement);
            if (current < 0) return;
            let next = current;
            if (ev.key === 'ArrowRight' || ev.key === 'ArrowDown') next = (current + 1) % buttons.length;
            else if (ev.key === 'ArrowLeft' || ev.key === 'ArrowUp') next = (current - 1 + buttons.length) % buttons.length;
            else if (ev.key === 'Home') next = 0;
            else if (ev.key === 'End') next = buttons.length - 1;
            else return;
            ev.preventDefault();
            buttons[next].focus();
            showStarterTab(tabs, next);
        });

        function defaultStarterIndex(list) {
            const q = String(location.search || '') + String(location.hash || '');
            const m = /(?:\?|&|#)tab=([a-z0-9_-]+)/i.exec(q);
            if (!m) return 0;
            const id = m[1].toLowerCase();
            for (let i = 0; i < list.length; i++) {
                if (String(list[i].id || '').toLowerCase() === id) return i;
            }
            return 0;
        }
        showStarterTab(tabs, defaultStarterIndex(tabs));
    }

    function loadStarter() {
        if (!starterEl) return;
        if (cfg.showStarterGuide === false) {
            starterEl.hidden = true;
            return;
        }
        const file = cfg.starterFile || 'starter.json';
        fetch(file, { cache: 'no-store' })
            .then(function (r) {
                if (!r.ok) throw new Error('HTTP ' + r.status);
                return r.json();
            })
            .then(renderStarter)
            .catch(function () {
                starterBody.innerHTML = '<p class="notes-error">Could not load starter.json. Check the file for a missing comma or quote, then restart fp_loadscreen.</p>';
            });
    }

    loadNotes();
    loadStarter();

    // -------- Fire, embers, falling bullets --------
    // Two canvases: behind the nest (glow, under-flames, bullets) and in
    // front (ring fire and embers). A clear ellipse matching the nest
    // artwork is skipped on the front canvas so fire never covers it.
    if (cfg.showFire === false) return;

    const back = document.getElementById('fx-back');
    const front = document.getElementById('fx-front');
    const bctx = back.getContext('2d', { alpha: true });
    const fctx = front.getContext('2d', { alpha: true });

    // Tall teardrop flame sprite (drawn once, reused). Tip at the top, hot base at the bottom.
    const SPR_W = 64, SPR_H = 128;
    const sprite = document.createElement('canvas');
    sprite.width = SPR_W;
    sprite.height = SPR_H;
    (function makeSprite() {
        const s = sprite.getContext('2d');
        const cx = SPR_W / 2;
        // Soft outer glow
        const glow = s.createRadialGradient(cx, 100, 2, cx, 88, 46);
        glow.addColorStop(0, 'rgba(255,160,30,0.55)');
        glow.addColorStop(1, 'rgba(255,80,0,0)');
        s.fillStyle = glow;
        s.fillRect(0, 40, SPR_W, SPR_H - 40);
        // Teardrop body, tip at y≈6, base at y≈118
        s.beginPath();
        s.moveTo(cx, 6);
        s.bezierCurveTo(cx + 10, 28, SPR_W - 2, 68, SPR_W - 8, 102);
        s.quadraticCurveTo(cx, 128, 8, 102);
        s.bezierCurveTo(2, 68, cx - 10, 28, cx, 6);
        s.closePath();
        const g = s.createLinearGradient(cx, 118, cx, 8);
        g.addColorStop(0, 'rgba(180,20,0,0.0)');
        g.addColorStop(0.12, 'rgba(255,70,0,0.55)');
        g.addColorStop(0.32, 'rgba(255,150,20,0.9)');
        g.addColorStop(0.55, 'rgba(255,220,90,0.95)');
        g.addColorStop(0.78, 'rgba(255,245,200,0.85)');
        g.addColorStop(1, 'rgba(255,255,255,0.0)');
        s.fillStyle = g;
        s.fill();
        // Hot core near the base
        const core = s.createRadialGradient(cx, 98, 0, cx, 94, 16);
        core.addColorStop(0, 'rgba(255,255,240,0.95)');
        core.addColorStop(0.45, 'rgba(255,210,80,0.65)');
        core.addColorStop(1, 'rgba(255,120,0,0)');
        s.fillStyle = core;
        s.beginPath();
        s.ellipse(cx, 98, 12, 18, 0, 0, Math.PI * 2);
        s.fill();
    })();

    const emberSprite = document.createElement('canvas');
    emberSprite.width = 16;
    emberSprite.height = 16;
    (function makeEmber() {
        const s = emberSprite.getContext('2d');
        const g = s.createRadialGradient(8, 8, 0, 8, 8, 8);
        g.addColorStop(0, 'rgba(255,255,220,1)');
        g.addColorStop(0.35, 'rgba(255,190,60,0.95)');
        g.addColorStop(0.7, 'rgba(255,90,10,0.4)');
        g.addColorStop(1, 'rgba(255,40,0,0)');
        s.fillStyle = g;
        s.fillRect(0, 0, 16, 16);
    })();

    const bullets = [];
    const bulletSrc = ['b0.png', 'b1.png', 'b2.png', 'b3.png'];
    if (cfg.showBullets !== false) {
        bulletSrc.forEach(function (src) {
            const im = new Image();
            im.src = src;
            bullets.push(im);
        });
    }

    // Clear-zone fractions from the nest PNG (content ellipse + padding).
    // Measured from the artwork: cx 0.505, cy 0.530, rx 0.47, ry 0.485,
    // then padded so flames sit just outside the twigs and illustrated fire.
    const ZONE = { cx: 0.505, cy: 0.530, rx: 0.50, ry: 0.525 };

    let W = 0, H = 0, dpr = 1;
    const nestBox = { cx: 0, cy: 0, rx: 0, ry: 0, ready: false };

    function measureNest() {
        if (!nestImg || !nestWrap) return;
        const r = nestImg.getBoundingClientRect();
        if (r.width < 8 || r.height < 8) return;
        nestBox.cx = r.left + r.width * ZONE.cx;
        nestBox.cy = r.top + r.height * ZONE.cy;
        nestBox.rx = r.width * ZONE.rx;
        nestBox.ry = r.height * ZONE.ry;
        nestBox.ready = true;
    }

    function inZone(x, y, pad) {
        if (!nestBox.ready) return false;
        const p = pad || 0;
        const ex = (x - nestBox.cx) / (nestBox.rx + p);
        const ey = (y - nestBox.cy) / (nestBox.ry + p);
        return (ex * ex + ey * ey) < 1;
    }

    // Keep particles and bullets off the QR, patch notes, starter guide, title, and loading bar
    // so text and the QR stay clear (fire can still pass behind opaque panels).
    const uiRects = [];
    const uiSelectors = ['#notes', '#starter', '.discord-qr', '.brand', '.load-ui'];
    function measureUI() {
        uiRects.length = 0;
        for (let i = 0; i < uiSelectors.length; i++) {
            const e = document.querySelector(uiSelectors[i]);
            if (!e || e.hidden) continue;
            const r = e.getBoundingClientRect();
            if (r.width < 4 || r.height < 4) continue;
            uiRects.push({ x: r.x, y: r.y, w: r.width, h: r.height });
        }
    }
    function inUI(x, y, pad) {
        const p = pad || 0;
        for (let i = 0; i < uiRects.length; i++) {
            const r = uiRects[i];
            if (x > r.x - p && x < r.x + r.w + p && y > r.y - p && y < r.y + r.h + p) return true;
        }
        return false;
    }

    function zoneEdge(angle, pad) {
        const p = pad || 0;
        return {
            x: nestBox.cx + Math.cos(angle) * (nestBox.rx + p),
            y: nestBox.cy + Math.sin(angle) * (nestBox.ry + p)
        };
    }

    const MAX_FLAME = 200;
    const MAX_EMBER = 90;
    const MAX_BULLET = 9;
    const flames = [];
    const embers = [];
    const falling = [];

    function rand(a, b) { return a + Math.random() * (b - a); }
    function irand(a, b) { return (a + Math.floor(Math.random() * (b - a + 1))); }

    function spawnFlame(kind) {
        if (flames.length >= MAX_FLAME) return;
        if (cfg.showFlames === false) return; // FiveM Project: flames off, glow/embers/bullets stay
        const p = { kind: kind || 'ground', front: false, life: 0, max: 0, x: 0, y: 0, vx: 0, vy: 0, size: 0, wobble: rand(0, Math.PI * 2), heat: rand(0.55, 1), tilt: rand(-0.28, 0.28) };
        const w = W, h = H;
        if (kind === 'ground' || !kind) {
            p.x = rand(-20, w + 20);
            p.y = h + rand(4, 28);
            p.vx = rand(-22, 22);
            p.vy = -rand(90, 210);
            p.size = rand(34, 78);
            p.max = rand(1.0, 2.1);
            p.front = false;
        } else if (kind === 'edge') {
            const left = Math.random() < 0.5;
            p.x = left ? rand(-10, w * 0.08) : rand(w * 0.92, w + 10);
            p.y = rand(h * 0.35, h + 10);
            p.vx = left ? rand(10, 44) : rand(-44, -10);
            p.vy = -rand(70, 180);
            p.size = rand(32, 84);
            p.max = rand(1.0, 2.0);
            p.front = false;
        } else if (kind === 'ring') {
            if (!nestBox.ready) return;
            // Prefer the top and sides — fire rises around the art.
            const ang = (Math.random() < 0.62)
                ? rand(-Math.PI * 0.95, -Math.PI * 0.05) // upper half
                : rand(0, Math.PI * 2);
            const edge = zoneEdge(ang, rand(14, 40));
            p.x = edge.x;
            p.y = edge.y;
            p.vx = Math.cos(ang) * rand(12, 48);
            p.vy = Math.sin(ang) * rand(6, 28) - rand(40, 110);
            p.size = rand(28, 72);
            p.max = rand(0.8, 1.6);
            p.front = true;
        } else if (kind === 'under') {
            if (!nestBox.ready) return;
            // Behind the bowl: rises into the nest and is covered by the artwork.
            const ang = rand(Math.PI * 0.15, Math.PI * 0.85);
            const edge = zoneEdge(ang, rand(-12, 8));
            p.x = edge.x;
            p.y = edge.y + rand(8, 28);
            p.vx = rand(-16, 16);
            p.vy = -rand(40, 110);
            p.size = rand(30, 72);
            p.max = rand(0.7, 1.4);
            p.front = false;
        }
        p.life = p.max;
        flames.push(p);
    }

    function spawnEmber() {
        if (embers.length >= MAX_EMBER) return;
        const fromRing = nestBox.ready && Math.random() < 0.55;
        const e = { x: 0, y: 0, vx: 0, vy: 0, life: 0, max: rand(1.6, 3.6), size: rand(2.2, 5.2), wobble: rand(0, 6.28), front: true };
        if (fromRing) {
            const ang = rand(0, Math.PI * 2);
            const edge = zoneEdge(ang, rand(4, 18));
            e.x = edge.x;
            e.y = edge.y;
        } else {
            e.x = rand(W * 0.12, W * 0.88);
            e.y = rand(H * 0.55, H + 8);
        }
        e.vx = rand(-18, 18);
        e.vy = -rand(35, 120);
        e.life = e.max;
        embers.push(e);
    }

    function spawnBullet() {
        if (falling.length >= MAX_BULLET || !bullets.length) return;
        const img = bullets[irand(0, bullets.length - 1)];
        // Prefer the open right side (the left is the patch-notes panel).
        // A few also fall in the gap between the panel and the nest.
        const lane = Math.random();
        let x;
        if (lane < 0.22) x = rand(W * 0.26, W * 0.36);
        else if (lane < 0.45) x = rand(W * 0.64, W * 0.74);
        else x = rand(W * 0.74, W * 0.93);
        falling.push({
            img: img,
            x: x,
            y: rand(-200, -30),
            vy: rand(42, 95),
            rot: rand(0, 360),
            rv: rand(-80, 80),
            size: rand(44, 72),
            alpha: rand(0.8, 1)
        });
    }

    function resize() {
        W = window.innerWidth;
        H = window.innerHeight;
        dpr = Math.min(window.devicePixelRatio || 1, 1.5);
        [back, front].forEach(function (c) {
            c.width = Math.floor(W * dpr);
            c.height = Math.floor(H * dpr);
            c.style.width = W + 'px';
            c.style.height = H + 'px';
        });
        bctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        fctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        measureNest();
        measureUI();
    }

    window.addEventListener('resize', resize);
    if (nestImg.complete) measureNest();
    else nestImg.addEventListener('load', measureNest);
    resize();

    let lastT = performance.now();

    // Seed a full scene so the first visible frame already has fire.
    (function warmup() {
        measureNest();
        for (let i = 0; i < 90; i++) {
            if (i % 1 === 0) spawnFlame('ground');
            if (i % 3 === 0) spawnFlame('edge');
            if (i % 2 === 0) spawnFlame('ring');
            if (i % 3 === 0) spawnFlame('under');
            if (i % 2 === 0) spawnEmber();
        }
        if (cfg.showBullets !== false) {
            for (let i = 0; i < MAX_BULLET; i++) spawnBullet();
        }
        // Advance so particles are spread out, not all at the spawn line.
        for (let s = 0; s < 90; s++) step(1 / 30, true);
    })();

    function step(dt, silent) {
        // Spawn rates, capped.
        const groundNeed = 90;
        const edgeNeed = 28;
        const ringNeed = 70;
        const underNeed = 24;
        const emberNeed = 80;
        let ground = 0, edge = 0, ring = 0, under = 0;
        for (let i = 0; i < flames.length; i++) {
            const k = flames[i].kind;
            if (k === 'ground') ground++;
            else if (k === 'edge') edge++;
            else if (k === 'ring') ring++;
            else under++;
        }
        while (ground < groundNeed) { spawnFlame('ground'); ground++; }
        while (edge < edgeNeed) { spawnFlame('edge'); edge++; }
        while (ring < ringNeed) { spawnFlame('ring'); ring++; }
        while (under < underNeed) { spawnFlame('under'); under++; }
        while (embers.length < emberNeed) spawnEmber();
        if (cfg.showBullets !== false) {
            while (falling.length < MAX_BULLET) spawnBullet();
        }

        for (let i = flames.length - 1; i >= 0; i--) {
            const p = flames[i];
            p.life -= dt;
            p.x += p.vx * dt + Math.sin(p.wobble + p.life * 7) * 16 * dt;
            p.y += p.vy * dt;
            p.vy -= 18 * dt;
            if (p.life <= 0 || p.y < -40) {
                flames.splice(i, 1);
            }
        }
        for (let i = embers.length - 1; i >= 0; i--) {
            const e = embers[i];
            e.life -= dt;
            e.x += e.vx * dt + Math.sin(e.wobble + e.life * 3) * 22 * dt;
            e.y += e.vy * dt;
            if (e.life <= 0 || e.y < -20) embers.splice(i, 1);
        }
        for (let i = falling.length - 1; i >= 0; i--) {
            const b = falling[i];
            b.y += b.vy * dt;
            b.rot += b.rv * dt;
            // If a bullet is heading through the clear zone, nudge it sideways
            // so it falls around the nest rather than through the art.
            if (nestBox.ready && inZone(b.x, b.y + b.size * 0.2, 8)) {
                b.x += (b.x < nestBox.cx ? -1 : 1) * 80 * dt;
            }
            // Steer clear of the QR, notes, title and loading bar.
            if (inUI(b.x, b.y, 28) || inUI(b.x, b.y + b.size * 0.3, 28)) {
                // Fade and kick away; drop it if it is already on top of UI.
                b.x += (b.x < W / 2 ? -1 : 1) * 110 * dt;
                b.alpha -= 1.6 * dt;
                if (b.alpha <= 0.15) {
                    falling.splice(i, 1);
                    continue;
                }
            }
            if (b.y > H + 80) {
                falling.splice(i, 1);
            }
        }

        if (silent) return;
        draw();
    }

    function drawFlame(ctx, p) {
        const t = Math.max(0, p.life / p.max);
        // Bright yellow at birth, orange mid, red at the end.
        const alpha = (t < 0.22 ? t / 0.22 : t) * 0.95 * p.heat;
        const sc = p.size * (0.6 + 0.5 * t);
        const h = sc * 2.05;
        // Particle position is the hot base; the tip points up.
        if (inUI(p.x, p.y - h * 0.4, 6)) return;
        ctx.globalAlpha = Math.max(0, Math.min(0.95, alpha));
        ctx.save();
        ctx.translate(p.x, p.y);
        ctx.rotate((p.tilt || 0) + Math.sin(p.wobble + p.life * 9) * 0.12);
        ctx.drawImage(sprite, -sc / 2, -h * 0.88, sc, h);
        ctx.restore();
    }

    function draw() {
        bctx.clearRect(0, 0, W, H);
        fctx.clearRect(0, 0, W, H);

        // Soft floor glow + a pulse behind the nest (back canvas).
        const pulse = 0.78 + 0.22 * Math.sin(performance.now() / 420);
        if (nestBox.ready) {
            const grd = bctx.createRadialGradient(nestBox.cx, nestBox.cy, nestBox.rx * 0.15, nestBox.cx, nestBox.cy, nestBox.rx * 1.85);
            grd.addColorStop(0, 'rgba(255,160,40,' + (0.22 * pulse) + ')');
            grd.addColorStop(0.45, 'rgba(220,70,8,' + (0.10 * pulse) + ')');
            grd.addColorStop(1, 'rgba(0,0,0,0)');
            bctx.globalAlpha = 1;
            bctx.fillStyle = grd;
            bctx.fillRect(0, 0, W, H);
        }
        const floor = bctx.createLinearGradient(0, H * 0.62, 0, H);
        floor.addColorStop(0, 'rgba(0,0,0,0)');
        floor.addColorStop(0.55, 'rgba(200,60,8,0.10)');
        floor.addColorStop(1, 'rgba(255,90,16,0.20)');
        bctx.fillStyle = floor;
        bctx.fillRect(0, 0, W, H);

        // Bullets behind everything else (around, not over, the nest).
        falling.forEach(function (b) {
            if (!b.img || !b.img.complete || !b.img.naturalWidth) return;
            // Skip drawing if still overlapping the artwork (they're on the back canvas,
            // so the nest would hide them, but skip to avoid a glimpse at the edges).
            if (inZone(b.x, b.y, 0)) return;
            if (inUI(b.x, b.y, 22)) return;
            const h = b.size;
            const w = h * (b.img.naturalWidth / b.img.naturalHeight);
            bctx.save();
            bctx.globalAlpha = b.alpha;
            bctx.translate(b.x, b.y);
            bctx.rotate(b.rot * Math.PI / 180);
            bctx.drawImage(b.img, -w / 2, -h / 2, w, h);
            bctx.restore();
        });

        bctx.globalCompositeOperation = 'lighter';
        fctx.globalCompositeOperation = 'lighter';

        for (let i = 0; i < flames.length; i++) {
            const p = flames[i];
            if (p.front) {
                // Never draw over the nest artwork: skip if inside the clear ellipse
                // (with a little extra padding so soft sprite edges stay off it).
                if (inZone(p.x, p.y, Math.max(8, p.size * 0.18))) continue;
                drawFlame(fctx, p);
            } else {
                drawFlame(bctx, p);
            }
        }
        for (let i = 0; i < embers.length; i++) {
            const e = embers[i];
            if (inZone(e.x, e.y, 8)) continue;
            if (inUI(e.x, e.y, 10)) continue;
            const t = Math.max(0, e.life / e.max);
            const ctx = e.y < (nestBox.cy || H * 0.5) ? fctx : bctx;
            ctx.globalAlpha = 0.35 + 0.65 * t;
            const s = e.size * (0.7 + t);
            ctx.drawImage(emberSprite, e.x - s, e.y - s, s * 2, s * 2);
        }

        bctx.globalCompositeOperation = 'source-over';
        fctx.globalCompositeOperation = 'source-over';
        bctx.globalAlpha = 1;
        fctx.globalAlpha = 1;
    }

    // Subtle flicker on the nest's own illustrated fire (brightness only,
    // the image itself is never covered).
    (function nestFlicker() {
        let t0 = performance.now();
        function flick(now) {
            const t = (now - t0) / 1000;
            const fl = 1 + 0.045 * Math.sin(t * 7.1) + 0.03 * Math.sin(t * 13.7) + 0.02 * Math.sin(t * 23);
            nestImg.style.filter = 'drop-shadow(0 8px 28px rgba(0,0,0,0.55)) brightness(' + fl.toFixed(3) + ')';
            requestAnimationFrame(flick);
        }
        requestAnimationFrame(flick);
    })();

    function frame(now) {
        const dt = Math.min(0.05, (now - lastT) / 1000);
        lastT = now;
        measureNest();
        measureUI();
        step(dt, false);
        requestAnimationFrame(frame);
    }
    requestAnimationFrame(frame);
})();
