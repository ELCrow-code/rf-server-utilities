// FiveM Project: hidden audio player for the custom in-car radio
const audio = new Audio();
audio.preload = 'auto';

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

window.addEventListener('message', function (e) {
    const d = e.data || {};
    if (d.action === 'play' && d.src) {
        audio.pause();
        audio.src = d.src;
        if (typeof d.volume === 'number') audio.volume = Math.max(0, Math.min(1, d.volume));
        const p = audio.play();
        if (p && p.catch) p.catch(function () { post('error', {}); });
    } else if (d.action === 'stop') {
        audio.pause();
        audio.removeAttribute('src');
        audio.load();
    } else if (d.action === 'volume' && typeof d.volume === 'number') {
        audio.volume = Math.max(0, Math.min(1, d.volume));
    } else if (d.action === 'pause') {
        audio.pause();
    } else if (d.action === 'resume') {
        audio.play().catch(function () {});
    }
});

audio.addEventListener('playing', function () { post('playing', {}); });
audio.addEventListener('ended', function () { post('ended', {}); });
audio.addEventListener('error', function () {
    if (audio.src) post('error', {});
});
