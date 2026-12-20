const audio = document.querySelector('#room-music');
const toggle = document.querySelector('#music-toggle');
let wasPlaying = false;
audio.volume = 0.35;

function updateToggle() {
  const playing = !audio.paused;
  toggle.setAttribute('aria-pressed', String(playing));
  toggle.classList.toggle('on', playing);
}

async function play() {
  try {
    await audio.play();
  } catch {
    updateToggle();
  }
}

toggle.addEventListener('click', () => {
  if (audio.paused) {
    void play();
  } else {
    audio.pause();
  }
});

for (const event of ['play', 'pause', 'ended', 'error']) {
  audio.addEventListener(event, updateToggle);
}

document.addEventListener('visibilitychange', () => {
  if (document.hidden) {
    wasPlaying = !audio.paused;
    audio.pause();
  } else if (wasPlaying) {
    wasPlaying = false;
    void play();
  }
});
