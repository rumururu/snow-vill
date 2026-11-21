/**
 * Village event buttons (same rules in the app): which seasonal button shows today, and the small sounds
 * (synthesized with Web Audio, no audio files). Sounds never throw: no AudioContext → silence.
 */

export type SeasonalEvent = "bell" | "fireworks";

/** 🔔 on Dec 24–25, 🎆 on Dec 31–Jan 1 (viewer's local date). */
export function seasonalEvent(today: Date): SeasonalEvent | null {
  const m = today.getMonth() + 1;
  const d = today.getDate();
  if (m === 12 && (d === 24 || d === 25)) return "bell";
  if ((m === 12 && d === 31) || (m === 1 && d === 1)) return "fireworks";
  return null;
}

let ctx: AudioContext | null = null;
function audio(): AudioContext | null {
  try {
    if (!ctx) {
      const C = window.AudioContext ?? (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
      if (!C) return null;
      ctx = new C();
    }
    if (ctx.state === "suspended") void ctx.resume();
    return ctx;
  } catch {
    return null;
  }
}

function noiseBurst(a: AudioContext, at: number, length: number, freq: number, gain: number) {
  const buf = a.createBuffer(1, Math.max(1, Math.floor(a.sampleRate * length)), a.sampleRate);
  const data = buf.getChannelData(0);
  for (let i = 0; i < data.length; i++) data[i] = (Math.random() * 2 - 1) * (1 - i / data.length) ** 2;
  const src = a.createBufferSource();
  src.buffer = buf;
  const f = a.createBiquadFilter();
  f.type = "bandpass";
  f.frequency.value = freq;
  f.Q.value = 1.2;
  const g = a.createGain();
  g.gain.value = gain;
  src.connect(f).connect(g).connect(a.destination);
  src.start(at);
}

/** Two short wooden knocks. */
export function playKnock() {
  const a = audio();
  if (!a) return;
  const t = a.currentTime + 0.02;
  noiseBurst(a, t, 0.06, 420, 1.6);
  noiseBurst(a, t + 0.15, 0.06, 380, 1.6);
}

/** A bell chime: two sine partials with a long decay. */
export function playBell() {
  const a = audio();
  if (!a) return;
  const t = a.currentTime + 0.02;
  for (const [freq, level] of [[880, 0.22], [1320, 0.1], [1760, 0.05]] as const) {
    const o = a.createOscillator();
    o.type = "sine";
    o.frequency.value = freq;
    const g = a.createGain();
    g.gain.setValueAtTime(0, t);
    g.gain.linearRampToValueAtTime(level, t + 0.01);
    g.gain.exponentialRampToValueAtTime(0.0001, t + 1.4);
    o.connect(g).connect(a.destination);
    o.start(t);
    o.stop(t + 1.5);
  }
}

/** A soft firework pop after `delay` seconds. */
export function playPop(delay = 0) {
  const a = audio();
  if (!a) return;
  noiseBurst(a, a.currentTime + 0.02 + delay, 0.35, 900, 0.9);
}
