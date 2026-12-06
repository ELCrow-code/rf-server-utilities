// FiveM Project: hidden audio player for the custom in-car radio
// Recreates the Audio element every track and watches for a stalled or
// missing ended event so the station keeps going after each song.

let audio = null;
let playGen = 0;
let stallTimer = null;
let loadTimer = null;

function resourceName() {
    try { return GetParentResourceName(); } catch (e) { return 'fp_radio'; }
}

function post(name, data) {
    fetch('https://' + resourceName() + '/' + name, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data || {}),
    }).catch(function () {});
}

function finiteDuration() {
    if (!audio) return 0;
    const d = audio.duration;
    if (typeof d === 'number' && isFinite(d) && d > 0 && d < 86400) return d;
    return 0;
}

function mediaUrl(src) {
    if (!src) return src;
    if (/^(https?:|nui:|blob:|data:)/i.test(src)) return src;
    return src.split('/').map(function (part) {
        if (!part) return part;
        try { return encodeURIComponent(decodeURIComponent(part)); }
        catch (e) { return encodeURIComponent(part); }
    }).join('/');
}

function clearTimers() {
    if (stallTimer) { clearInterval(stallTimer); stallTimer = null; }
    if (loadTimer) { clearTimeout(loadTimer); loadTimer = null; }
}

function killAudio() {
    clearTimers();
    if (!audio) return;
    try {
        audio.onplaying = null;
        audio.onended = null;
        audio.onerror = null;
        audio.onloadedmetadata = null;
        audio.pause();
        audio.removeAttribute('src');
        audio.load();
    } catch (e) {}
    audio = null;
}

function startWatch(gen) {
    clearTimers();
    let lastTime = 0;
    let lastMove = Date.now();
    let started = false;
    let endedSent = false;

    function send(name) {
        if (gen !== playGen || endedSent) return;
        endedSent = true;
        clearTimers();
        post(name, { gen: gen });
    }

    loadTimer = setTimeout(function () {
        if (gen !== playGen || started) return;
        send('error');
    }, 12000);

    stallTimer = setInterval(function () {
        if (gen !== playGen || !audio || endedSent) return;
        if (audio.paused) return;
        const t = audio.currentTime || 0;
        const dur = finiteDuration();
        if (started && dur > 0 && t >= Math.max(0, dur - 0.35)) {
            send('ended');
            return;
        }
        if (t > lastTime + 0.05) {
            lastTime = t;
            lastMove = Date.now();
            started = true;
        } else if (started && Date.now() - lastMove > 4000) {
            // FiveM Project: only treat a stall as the end of the song if
            // duration is unknown, or we are already in the last second
            if (dur <= 0 || t >= Math.max(0, dur - 1.0)) {
                send('ended');
            }
        }
    }, 400);
}

function bindAudio(gen) {
    audio.addEventListener('playing', function () {
        if (gen !== playGen) return;
        if (loadTimer) { clearTimeout(loadTimer); loadTimer = null; }
        post('playing', { gen: gen, duration: finiteDuration() });
    });
    audio.addEventListener('loadedmetadata', function () {
        if (gen !== playGen) return;
        const d = finiteDuration();
        if (d > 0) post('metadata', { gen: gen, duration: d });
    });
    audio.addEventListener('ended', function () {
        if (gen !== playGen) return;
        clearTimers();
        post('ended', { gen: gen });
    });
    audio.addEventListener('error', function () {
        if (gen !== playGen) return;
        if (audio && audio.src) {
            clearTimers();
            post('error', { gen: gen });
        }
    });
}

window.addEventListener('message', function (e) {
    const d = e.data || {};
    if (d.action === 'play' && d.src) {
        playGen += 1;
        const gen = playGen;
        killAudio();
        audio = new Audio();
        audio.preload = 'auto';
        if (typeof d.volume === 'number') audio.volume = Math.max(0, Math.min(1, d.volume));
        bindAudio(gen);
        startWatch(gen);
        audio.src = mediaUrl(d.src);
        audio.load();
        const p = audio.play();
        if (p && p.catch) p.catch(function () {
            if (gen !== playGen) return;
            clearTimers();
            post('error', { gen: gen });
        });
    } else if (d.action === 'stop') {
        playGen += 1;
        killAudio();
    } else if (d.action === 'volume' && typeof d.volume === 'number') {
        if (audio) audio.volume = Math.max(0, Math.min(1, d.volume));
    } else if (d.action === 'pause') {
        if (audio) audio.pause();
    } else if (d.action === 'resume') {
        if (audio) audio.play().catch(function () {});
    }
});
