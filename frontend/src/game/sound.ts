//20241476-김도훈-(2026-12-17)
/**
 * 노래 재생. audio 태그는 "몇 초 뒤 정확히 1초만" 을 맞추지 못해 Web Audio 로 예약 재생한다.
 * 휴대폰은 화면을 한 번 눌러야 소리를 낼 수 있으므로, 입장하기나 소리 켜기 버튼에서 unlock 을 부른다.
 */
class SoundPlayer {
  private context: AudioContext | null = null;
  private loaded = new Map<string, Promise<AudioBuffer>>();
  private source: AudioBufferSourceNode | null = null;
  private listeners = new Set<() => void>();

  private open(): AudioContext {
    if (!this.context) {
      this.context = new AudioContext();
      this.context.onstatechange = () => this.listeners.forEach((listener) => listener());
    }
    return this.context;
  }

  unlock(): void {
    void this.open().resume();
  }

  isReady = (): boolean => this.context?.state === "running";

  subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener);
    return () => this.listeners.delete(listener);
  };

  load(url: string): Promise<AudioBuffer> {
    let buffer = this.loaded.get(url);
    if (!buffer) {
      buffer = fetch(url)
        .then((response) => (response.ok ? response.arrayBuffer() : Promise.reject(new Error(`미리듣기 ${response.status}`))))
        .then((bytes) => this.open().decodeAudioData(bytes));
      // 풀린 소리는 곡마다 10MB 가까이 된다. 지금 곡과 바로 앞 곡만 남긴다
      for (const old of [...this.loaded.keys()].slice(0, -1)) this.loaded.delete(old);
      this.loaded.set(url, buffer);
      buffer.catch(() => this.loaded.delete(url));
    }
    return buffer;
  }

  /** 이 기기 시계로 at(ms)에 시작해 durationMs 만 들려준다. 이미 지났으면 남은 만큼만 튼다. */
  async playAt(url: string, startMs: number, at: number, durationMs: number): Promise<void> {
    const buffer = await this.load(url);
    const wait = at - Date.now();
    const late = Math.max(0, -wait);
    if (late < durationMs) {
      this.start(buffer, Math.max(0, wait) / 1000, (startMs + late) / 1000, (durationMs - late) / 1000);
    }
  }

  async playOn(url: string, startMs: number): Promise<void> {
    const buffer = await this.load(url);
    this.start(buffer, 0, startMs / 1000, buffer.duration - startMs / 1000);
  }

  private start(buffer: AudioBuffer, wait: number, offset: number, duration: number): void {
    const context = this.open();
    this.stop();
    // 블루투스 이어폰처럼 늦게 들리는 기기는 그만큼 일찍 튼다
    const when = context.currentTime + Math.max(0, wait - (context.outputLatency || 0));
    const volume = context.createGain();
    volume.gain.setValueAtTime(0, when);
    volume.gain.linearRampToValueAtTime(1, when + 0.008);
    volume.gain.setValueAtTime(1, when + duration - 0.02);
    volume.gain.linearRampToValueAtTime(0, when + duration);
    const source = context.createBufferSource();
    source.buffer = buffer;
    source.connect(volume).connect(context.destination);
    source.start(when, offset, duration);
    this.source = source;
  }

  stop(): void {
    this.source?.stop();
    this.source = null;
  }

  /** 소리 확인용 짧은 세 음. */
  chime(): void {
    const context = this.open();
    [523, 659, 784].forEach((frequency, index) => {
      const at = context.currentTime + index * 0.14;
      const tone = context.createOscillator();
      const volume = context.createGain();
      tone.type = "triangle";
      tone.frequency.value = frequency;
      volume.gain.setValueAtTime(0.25, at);
      volume.gain.exponentialRampToValueAtTime(0.001, at + 0.3);
      tone.connect(volume).connect(context.destination);
      tone.start(at);
      tone.stop(at + 0.3);
    });
  }
}

export const sound = new SoundPlayer();
