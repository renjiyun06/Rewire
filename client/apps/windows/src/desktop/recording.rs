//! WinMM owns each prepared buffer until reset/unprepare. Only worker threads
//! touch device handles. Closing the UI drops the command channel and stops I/O.
use std::{
    mem::size_of,
    ptr,
    sync::{
        Arc, Mutex,
        mpsc::{self, Receiver, RecvTimeoutError, Sender},
    },
    thread,
    time::{Duration, Instant},
};
use windows_sys::Win32::Media::Audio::*;

pub(super) const MAX_MS: u64 = 5 * 60 * 60 * 1000;
const RATE: u32 = 32_000;
const HEADER: u32 = size_of::<WAVEHDR>() as u32;
const FMT: [u8; 32] = [
    87, 65, 86, 69, 102, 109, 116, 32, 16, 0, 0, 0, 1, 0, 1, 0, 128, 62, 0, 0, 0, 125, 0, 0, 2, 0,
    16, 0, 100, 97, 116, 97,
];
type AudioResult<T> = Result<T, &'static str>;

const FMT_8: [u8; 32] = {
    let mut bytes = FMT;
    bytes[16] = 64;
    bytes[17] = 31;
    bytes[20] = 128;
    bytes[21] = 62;
    bytes
};
fn format(sample_rate: u32) -> WAVEFORMATEX {
    WAVEFORMATEX {
        wFormatTag: WAVE_FORMAT_PCM as u16,
        nChannels: 1,
        nSamplesPerSec: sample_rate,
        nAvgBytesPerSec: sample_rate * 2,
        nBlockAlign: 2,
        wBitsPerSample: 16,
        cbSize: 0,
    }
}
// XFYun accepts both 16 and 8 kHz mono, with a separate cap on file bytes.
// Only downsample if the full-rate file would exceed that cap. Low-pass
// before discarding every second sample. Symmetric 15-tap half-band FIR,
// coefficients in Q15, with endpoint extension and unity gain at DC.
fn half_rate(pcm: &[u8]) -> AudioResult<Vec<u8>> {
    let count = pcm.len() / 2;
    let sample = |i: usize| {
        let j = 2 * i.min(count - 1);
        i16::from_le_bytes([pcm[j], pcm[j + 1]]) as i32
    };
    let mut out = Vec::new();
    out.try_reserve_exact(44 + 2 * count.div_ceil(2))
        .map_err(|_| "内存不足，无法处理长录音。")?;
    out.resize(44, 0);
    for i in (0..count).step_by(2) {
        let pair = |d| sample(i.saturating_sub(d)) + sample(i + d);
        let value = (16384 * sample(i) + 10100 * pair(1) - 2400 * pair(3) + 600 * pair(5)
            - 108 * pair(7)
            + 16384)
            >> 15;
        out.extend_from_slice(&(value.clamp(-32768, 32767) as i16).to_le_bytes());
    }
    Ok(out)
}
fn finalize(mut wav: Vec<u8>, size: usize) -> AudioResult<Vec<u8>> {
    if !(3200..=MAX_MS as usize * 32).contains(&size) || size % 2 != 0 || size + 44 > wav.len() {
        return Err("录音过短或设备没有返回音频，请重新录制。");
    }
    wav.truncate(44 + size);
    let reduced = wav.len() > crate::wire::VOICE_BYTES;
    if reduced {
        wav = half_rate(&wav[44..])?;
    }
    let size = wav.len() - 44;
    wav[..4].copy_from_slice(b"RIFF");
    wav[4..8].copy_from_slice(&(size as u32 + 36).to_le_bytes());
    wav[8..40].copy_from_slice(if reduced { &FMT_8 } else { &FMT });
    wav[40..44].copy_from_slice(&(size as u32).to_le_bytes());
    Ok(wav)
}
pub(super) fn duration(wav: &[u8]) -> Option<u64> {
    let n = wav.len().checked_sub(44)?;
    let scale = if wav[8..40] == FMT {
        32
    } else if wav[8..40] == FMT_8 {
        16
    } else {
        return None;
    };
    (n >= 100 * scale
        && wav.len() <= crate::wire::VOICE_BYTES
        && n <= MAX_MS as usize * scale
        && n % 2 == 0
        && &wav[..4] == b"RIFF"
        && wav[4..8] == (n as u32 + 36).to_le_bytes()
        && wav[40..44] == (n as u32).to_le_bytes())
    .then_some((n / scale) as u64)
}
// One column is 40 ms of 16-bit mono PCM. Show the last 800 ms, including
// quiet blocks. Only this small snapshot crosses into the UI while recording.
pub(super) const FRAME_MS: u64 = 40;
const FRAME_BYTES: usize = (FRAME_MS * RATE as u64 / 1000) as usize;
const SLOTS: usize = 10;
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub(super) enum Phase {
    #[default]
    Active,
    Pausing,
    Paused,
    Resuming,
    ResumeFailed,
}
impl Phase {
    pub fn can_resume(self) -> bool {
        matches!(self, Self::Paused | Self::ResumeFailed)
    }
}
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(super) enum Input {
    Pause,
    Resume,
    Finish,
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub(super) struct Meter {
    pub phase: Phase,
    pub ms: u64,
    pub bars: [u8; 20],
}
impl Meter {
    fn halt(&mut self, bytes: usize, phase: Phase) {
        self.ms = bytes as u64 * 1000 / RATE as u64;
        self.bars.fill(0);
        self.phase = phase;
    }
    fn started(&mut self) {
        if self.phase == Phase::Resuming {
            self.phase = Phase::Active;
        }
    }
    fn push(&mut self, pcm: &[u8], total: usize) {
        // Use RMS in dBFS so normal speech is visible without amplifying silence.
        // Square in i64, including -32768. Fast attack, gentle release.
        let power: i64 = pcm
            .chunks_exact(2)
            .map(|b| {
                let v = i16::from_le_bytes([b[0], b[1]]) as i64;
                v * v
            })
            .sum();
        let mean = power as f64 / (pcm.len() / 2) as f64;
        let db = 10.0 * (mean.max(1.0) / 32768.0_f64.powi(2)).log10();
        let level = ((db + 56.) * 2.).clamp(0., 100.).round() as u8;
        let tail = self.bars.last().copied().unwrap_or(0) as u16 * 7 / 10;
        self.bars.rotate_left(1);
        *self.bars.last_mut().unwrap() = level.max(tail as u8);
        self.ms = total as u64 * 1000 / RATE as u64;
    }
}
type SharedMeter = Arc<Mutex<Meter>>;

pub(super) struct Capture {
    commands: Sender<Input>,
    meter: SharedMeter,
    pub result: Receiver<AudioResult<Vec<u8>>>,
}
impl Capture {
    pub fn start(limit: u64) -> AudioResult<Self> {
        let (commands, cmd) = mpsc::channel();
        let (tx, result) = mpsc::channel();
        let meter = SharedMeter::default();
        let worker = meter.clone();
        thread::Builder::new()
            .name("voice-input".into())
            .spawn(move || {
                let _ = tx.send(capture_with(
                    cmd,
                    limit.min(MAX_MS),
                    &worker,
                    record_segment,
                ));
            })
            .map_err(|_| "无法启动录音线程。")?;
        Ok(Self {
            commands,
            meter,
            result,
        })
    }
    pub fn meter(&self) -> Meter {
        *self.meter.lock().unwrap()
    }
    pub fn toggle_pause(&self) {
        let mut meter = self.meter.lock().unwrap();
        let (cmd, next) = match meter.phase {
            Phase::Active => (Input::Pause, Phase::Pausing),
            Phase::Paused | Phase::ResumeFailed => (Input::Resume, Phase::Resuming),
            _ => return,
        };
        if self.commands.send(cmd).is_ok() {
            meter.phase = next;
        }
    }
    pub fn finish(&self) {
        let _ = self.commands.send(Input::Finish);
    }
}

// Fixed locations for both the header and samples until the driver returns them.
#[derive(Clone, Copy)]
struct Block {
    header: WAVEHDR,
    bytes: [u8; FRAME_BYTES],
}
struct Take {
    wav: Vec<u8>,
    max: usize,
}
impl Take {
    fn new(limit: u64) -> Self {
        let max = 44 + (limit * RATE as u64 / 1000) as usize;
        let mut wav = Vec::with_capacity(max.min(1024 * 1024));
        wav.resize(44, 0);
        Self { wav, max }
    }
    fn append(&mut self, block: &Block, meter: Option<&SharedMeter>) -> AudioResult<()> {
        let count = block.header.dwBytesRecorded as usize;
        if count > FRAME_BYTES || count % 2 != 0 {
            return Err("麦克风返回的音频长度无效。");
        }
        let n = count.min(self.max - self.wav.len());
        if n > 0 {
            let pcm = &block.bytes[..n];
            if self.wav.capacity() - self.wav.len() < n {
                let more = self
                    .wav
                    .len()
                    .min(32 * 1024 * 1024)
                    .min(self.max - self.wav.len())
                    .max(n);
                self.wav
                    .try_reserve_exact(more)
                    .map_err(|_| "内存不足，无法继续录音。")?;
            }
            self.wav.extend_from_slice(pcm);
            if let Some(meter) = meter {
                meter.lock().unwrap().push(pcm, self.wav.len() - 44);
            }
        }
        Ok(())
    }
    fn drain(&mut self, blocks: &[Block], next: usize) -> AudioResult<()> {
        for block in blocks[next..].iter().chain(&blocks[..next]) {
            self.append(block, None)?;
        }
        Ok(())
    }
    fn finish(self) -> AudioResult<Vec<u8>> {
        let len = self.wav.len() - 44;
        finalize(self.wav, len)
    }
}

// A take owns one growing PCM stream. Each active interval opens and closes
// its own input device, so a pause neither retains the microphone nor adds
// silence. Only delivered samples count against the provider's limit.
fn capture_with(
    rx: Receiver<Input>,
    limit: u64,
    meter: &SharedMeter,
    mut segment: impl FnMut(&Receiver<Input>, &mut Take, &SharedMeter) -> AudioResult<bool>,
) -> AudioResult<Vec<u8>> {
    let mut audio = Take::new(limit);
    loop {
        let paused = match segment(&rx, &mut audio, meter) {
            Ok(false) => break,
            Ok(true) if audio.wav.len() == audio.max => break,
            Ok(true) => Phase::Paused,
            Err(_) if meter.lock().unwrap().phase == Phase::Resuming => Phase::ResumeFailed,
            Err(e) => return Err(e),
        };
        meter.lock().unwrap().halt(audio.wav.len() - 44, paused);
        loop {
            match rx.recv() {
                Ok(Input::Resume) => break,
                Ok(Input::Pause) => continue,
                Ok(Input::Finish) => return audio.finish(),
                Err(_) => return Err("已取消录音。"),
            }
        }
    }
    audio.finish()
}

// The worker has its own Windows message queue. A returned MM_WIM_DATA names
// the next readable block. Never sample a buffer still being written by WinMM.
// Return true only after the device is closed for a pause.
fn record_segment(
    rx: &Receiver<Input>,
    audio: &mut Take,
    meter: &SharedMeter,
) -> AudioResult<bool> {
    use windows_sys::Win32::{
        Media::MM_WIM_DATA,
        System::Threading::GetCurrentThreadId,
        UI::WindowsAndMessaging::{MSG, PM_NOREMOVE, PM_REMOVE, PeekMessageW},
    };
    let mut pause = false;
    let mut blocks = vec![
        Block {
            header: WAVEHDR::default(),
            bytes: [0; FRAME_BYTES]
        };
        SLOTS
    ];
    let base = blocks.as_mut_ptr();
    let mut dev = ptr::null_mut();
    let mut msg = MSG::default();
    let mut next = 0;
    let mut prepared = 0;
    // SAFETY: the allocation is never resized or moved while the driver owns it.
    // Only form references to returned blocks. All paths after open reset the
    // device, release the prepared headers and close it before freeing storage.
    unsafe {
        PeekMessageW(&mut msg, ptr::null_mut(), 0, 0, PM_NOREMOVE);
        if waveInOpen(
            &mut dev,
            WAVE_MAPPER,
            &format(16000),
            GetCurrentThreadId() as usize,
            0,
            CALLBACK_THREAD,
        ) != 0
        {
            return Err("无法打开麦克风，请检查 Windows 的麦克风权限和默认输入设备。");
        }
        let mut result = (|| -> AudioResult<()> {
            for i in 0..SLOTS {
                let block = base.add(i);
                let h = &raw mut (*block).header;
                (*h).lpData = (&raw mut (*block).bytes).cast();
                (*h).dwBufferLength = FRAME_BYTES as u32;
                if waveInPrepareHeader(dev, h, HEADER) != 0 {
                    return Err("录音设备启动失败。");
                }
                prepared += 1;
                if waveInAddBuffer(dev, h, HEADER) != 0 {
                    return Err("录音设备启动失败。");
                }
            }
            if waveInStart(dev) != 0 {
                return Err("录音设备启动失败。");
            }
            meter.lock().unwrap().started();
            let remaining_ms = ((audio.max - audio.wav.len()) as u64 * 1000).div_ceil(RATE as u64);
            let end = Instant::now() + Duration::from_millis(remaining_ms);
            loop {
                let remaining = end.saturating_duration_since(Instant::now());
                if remaining.is_zero() {
                    return Ok(());
                }
                match rx.recv_timeout(remaining.min(Duration::from_millis(FRAME_MS / 2))) {
                    Ok(Input::Pause) => {
                        pause = true;
                        return Ok(());
                    }
                    Ok(Input::Finish) => return Ok(()),
                    Err(RecvTimeoutError::Disconnected) => return Err("已取消录音。"),
                    Ok(Input::Resume) | Err(RecvTimeoutError::Timeout) => (),
                }
                while PeekMessageW(
                    &mut msg,
                    ptr::null_mut(),
                    MM_WIM_DATA,
                    MM_WIM_DATA,
                    PM_REMOVE,
                ) != 0
                {
                    let block = base.add(next);
                    let h = &raw mut (*block).header;
                    if msg.wParam != dev as usize || msg.lParam != h as isize {
                        return Err("录音设备返回的音频顺序异常，请重新录制。");
                    }
                    audio.append(&*block, Some(meter))?;
                    if audio.wav.len() == audio.max {
                        return Ok(());
                    }
                    // Clear the previous count so that a reset cannot duplicate a block.
                    (*h).dwBytesRecorded = 0;
                    if waveInAddBuffer(dev, h, HEADER) != 0 {
                        return Err("录音设备中断，请检查麦克风。");
                    }
                    next = (next + 1) % SLOTS;
                }
            }
        })();
        if waveInReset(dev) != 0 {
            result = Err("无法正常结束录音。");
        } else if result.is_ok() {
            // Includes completions not yet dequeued and the final partial block.
            result = audio.drain(&blocks, next);
        }
        let mut released = true;
        for i in 0..prepared {
            if waveInUnprepareHeader(dev, &raw mut (*base.add(i)).header, HEADER) != 0 {
                released = false;
            }
        }
        if waveInClose(dev) != 0 {
            released = false;
        }
        // Reset also posts completions for unused buffers. Discard every message
        // from the retired device before Windows can reuse a header or handle.
        while PeekMessageW(&mut msg, ptr::null_mut(), 0, 0, PM_REMOVE) != 0 {}
        if !released {
            // A failing driver might still hold pointers into this allocation.
            std::mem::forget(blocks);
            return Err("无法释放录音设备，请检查麦克风。");
        }
        result?;
    }
    Ok(pause)
}

pub(super) struct Playback {
    pub id: String,
    pub paused: bool,
    cmd: Sender<bool>,
    pub result: Receiver<AudioResult<()>>,
}
impl Playback {
    pub fn start(id: String, wav: Arc<[u8]>) -> AudioResult<Self> {
        duration(&wav).ok_or("语音格式无效。")?;
        let (cmd, rx) = mpsc::channel();
        let (tx, result) = mpsc::channel();
        thread::Builder::new()
            .name("voice-output".into())
            .spawn(move || {
                let _ = tx.send(play(
                    rx,
                    &wav[44..],
                    if wav[8..40] == FMT { 16000 } else { 8000 },
                ));
            })
            .map_err(|_| "无法启动播放线程。")?;
        Ok(Self {
            id,
            paused: false,
            cmd,
            result,
        })
    }
    pub fn toggle(&mut self) {
        self.paused = !self.paused;
        let _ = self.cmd.send(self.paused);
    }
}
fn play(rx: Receiver<bool>, pcm: &[u8], sample_rate: u32) -> AudioResult<()> {
    let mut dev = ptr::null_mut();
    let mut header = WAVEHDR {
        lpData: pcm.as_ptr().cast_mut(),
        dwBufferLength: pcm.len() as u32,
        ..Default::default()
    };
    // SAFETY: waveOut only reads PCM. Its backing Arc is held by the worker.
    // Use the device completion event; do not poll shared header fields.
    use windows_sys::Win32::{
        Foundation::{CloseHandle, WAIT_OBJECT_0},
        System::Threading::{CreateEventW, ResetEvent, WaitForSingleObject},
    };
    unsafe {
        let event = CreateEventW(ptr::null(), 1, 0, ptr::null());
        if event.is_null() {
            return Err("无法启动播放。");
        }
        if waveOutOpen(
            &mut dev,
            WAVE_MAPPER,
            &format(sample_rate),
            event as usize,
            0,
            CALLBACK_EVENT,
        ) != 0
        {
            CloseHandle(event);
            return Err("无法打开扬声器，请检查默认播放设备。");
        }
        let prepared = waveOutPrepareHeader(dev, &mut header, HEADER) == 0;
        ResetEvent(event);
        let mut ok = prepared && waveOutWrite(dev, &mut header, HEADER) == 0;
        while ok && WaitForSingleObject(event, 0) != WAIT_OBJECT_0 {
            match rx.recv_timeout(Duration::from_millis(40)) {
                Ok(true) => ok = waveOutPause(dev) == 0,
                Ok(false) => ok = waveOutRestart(dev) == 0,
                Err(RecvTimeoutError::Disconnected) => break,
                Err(RecvTimeoutError::Timeout) => {}
            }
        }
        waveOutReset(dev);
        if prepared {
            waveOutUnprepareHeader(dev, &mut header, HEADER);
        }
        waveOutClose(dev);
        CloseHandle(event);
        if !ok {
            return Err("播放失败，请检查声音输出设备。");
        }
    }
    Ok(())
}

#[cfg(test)]
pub(super) struct SimulatedMic {
    pub commands: Receiver<Input>,
    done: Sender<AudioResult<Vec<u8>>>,
    meter: SharedMeter,
    take: Take,
}
#[cfg(test)]
impl SimulatedMic {
    pub fn pair() -> (Capture, Self) {
        let (commands, cmd) = mpsc::channel();
        let (done, result) = mpsc::channel();
        let meter = SharedMeter::default();
        (
            Capture {
                commands,
                result,
                meter: meter.clone(),
            },
            Self {
                commands: cmd,
                done,
                meter,
                take: Take::new(5000),
            },
        )
    }
    pub fn acknowledge(&mut self) {
        match self.commands.try_recv().unwrap() {
            Input::Pause => self
                .meter
                .lock()
                .unwrap()
                .halt(self.take.wav.len() - 44, Phase::Paused),
            Input::Resume => self.meter.lock().unwrap().started(),
            Input::Finish => panic!("expected pause or resume"),
        }
    }
    pub fn feed(&mut self, sample: i16) {
        if self.meter.lock().unwrap().phase != Phase::Active {
            return;
        }
        let mut block = Block {
            header: WAVEHDR::default(),
            bytes: [0; FRAME_BYTES],
        };
        block.header.dwBytesRecorded = FRAME_BYTES as u32;
        for pair in block.bytes.chunks_exact_mut(2) {
            pair.copy_from_slice(&sample.to_le_bytes());
        }
        self.take.append(&block, Some(&self.meter)).unwrap();
    }
    pub fn complete(self) {
        self.done.send(self.take.finish()).unwrap();
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn paused_take_keeps_both_sides_and_excludes_the_gap() {
        let (commands, rx) = mpsc::channel();
        let (done, result) = mpsc::channel();
        let meter = SharedMeter::default();
        let cap = Capture {
            commands,
            meter: meter.clone(),
            result,
        };
        let worker = thread::spawn(move || {
            let mut n = 0;
            let take = capture_with(rx, 200, &meter, |rx, audio, meter| {
                n += 1;
                if n == 2 {
                    return Err("device busy");
                }
                meter.lock().unwrap().started();
                let b = Block {
                    header: WAVEHDR {
                        dwBytesRecorded: FRAME_BYTES as u32,
                        ..WAVEHDR::default()
                    },
                    bytes: [n; FRAME_BYTES],
                };
                audio.append(&b, Some(meter))?;
                audio.append(&b, Some(meter))?;
                match rx.recv_timeout(Duration::from_secs(3)).unwrap() {
                    Input::Pause => Ok(true),
                    _ => panic!("expected pause"),
                }
            });
            done.send(take).unwrap();
        });
        let wait = |phase, ms| {
            let until = Instant::now() + Duration::from_secs(2);
            loop {
                let m = cap.meter();
                if m.phase == phase && m.ms == ms {
                    break;
                }
                assert!(Instant::now() < until, "unexpected status {m:?}");
                thread::sleep(Duration::from_millis(2));
            }
        };
        wait(Phase::Active, 80);
        cap.toggle_pause();
        wait(Phase::Paused, 80);
        thread::sleep(Duration::from_millis(240));
        assert_eq!(cap.meter().ms, 80);
        cap.toggle_pause();
        wait(Phase::ResumeFailed, 80);
        cap.toggle_pause();
        wait(Phase::Active, 160);
        cap.toggle_pause();
        wait(Phase::Paused, 160);
        cap.finish();
        let wav = cap
            .result
            .recv_timeout(Duration::from_secs(2))
            .unwrap()
            .unwrap();
        worker.join().unwrap();
        assert_eq!(duration(&wav), Some(160));
        assert_eq!(&wav[44..44 + 2 * FRAME_BYTES], &[1; 2 * FRAME_BYTES]);
        assert_eq!(&wav[44 + 2 * FRAME_BYTES..], &[3; 2 * FRAME_BYTES]);
    }
    #[test]
    fn repeated_pauses_share_one_sample_budget_and_cancel_drops_audio() {
        let (tx, rx) = mpsc::channel();
        let meter = SharedMeter::default();
        tx.send(Input::Resume).unwrap();
        tx.send(Input::Resume).unwrap();
        drop(tx);
        let mut parts = 0;
        let mut span = |_: &Receiver<Input>, audio: &mut Take, meter: &SharedMeter| {
            parts += 1;
            let b = Block {
                header: WAVEHDR {
                    dwBytesRecorded: FRAME_BYTES as u32,
                    ..WAVEHDR::default()
                },
                bytes: [5; FRAME_BYTES],
            };
            audio.append(&b, Some(meter))?;
            Ok(true)
        };
        let wav = capture_with(rx, 105, &meter, &mut span).unwrap();
        assert_eq!(duration(&wav), Some(105));
        let (tx, rx) = mpsc::channel();
        drop(tx);
        assert!(capture_with(rx, 500, &meter, span).is_err());
        assert_eq!(parts, 4);
    }
    #[test]
    fn meter_follows_pcm_energy_and_fades_to_a_flat_baseline() {
        let (capture, mut mic) = SimulatedMic::pair();
        mic.feed(0);
        mic.feed(8);
        assert_eq!(capture.meter().bars, [0; 20]);
        mic.feed(-320);
        mic.feed(3200);
        mic.feed(i16::MIN);
        let m = capture.meter();
        assert_eq!(m.ms, 200);
        assert!(m.bars[17] > 0 && m.bars[17] < m.bars[18] && m.bars[18] < m.bars[19]);
        assert_eq!(m.bars[19], 100);
        mic.feed(0);
        assert_eq!(&capture.meter().bars[18..], &[100, 70]);
        for _ in 0..40 {
            mic.feed(0)
        }
        assert_eq!(capture.meter().bars, [0; 20]);
        mic.complete();
        let wav = capture.result.recv().unwrap().unwrap();
        assert_eq!(duration(&wav), Some(1840));
        assert_eq!(
            &wav[44 + FRAME_BYTES * 4..46 + FRAME_BYTES * 4],
            &i16::MIN.to_le_bytes()
        );
    }
    #[test]
    fn stop_preserves_queued_frames_and_partial_tail_in_ring_order() {
        let block = |byte, n| Block {
            header: WAVEHDR {
                dwBytesRecorded: n as u32,
                ..Default::default()
            },
            bytes: [byte; FRAME_BYTES],
        };
        let blocks = [
            block(3, FRAME_BYTES),
            block(4, 318),
            block(0, 0),
            block(2, FRAME_BYTES),
        ];
        for limit in [105, 500] {
            let mut audio = Take::new(limit);
            audio.append(&block(1, FRAME_BYTES), None).unwrap();
            audio.drain(&blocks, 3).unwrap();
            let wav = audio.finish().unwrap();
            let mut expected = [
                vec![1; FRAME_BYTES],
                vec![2; FRAME_BYTES],
                vec![3; FRAME_BYTES],
                vec![4; 318],
            ]
            .concat();
            expected.truncate(limit as usize * 32);
            assert_eq!(wav.len(), expected.len() + 44);
            assert_eq!(&wav[44..], &expected);
            assert_eq!(duration(&wav), Some(expected.len() as u64 / 32));
        }
        for bad in [1, FRAME_BYTES + 2] {
            assert!(Take::new(500).append(&block(0, bad), None).is_err());
        }
    }
    #[test]
    fn full_five_hours_fit_in_one_file_without_losing_the_tail() {
        let n = 5 * 3600 * 32000;
        assert_eq!(MAX_MS, 18_000_000);
        assert!(Take::new(MAX_MS).wav.capacity() < 2 * 1024 * 1024);
        let mut raw = vec![0; n + 44];
        raw[n..].fill(0x33);
        let mut wav = finalize(raw, n).unwrap();
        assert_eq!(wav.len(), 288_000_044);
        assert_eq!(duration(&wav), Some(18_000_000));
        assert_eq!(&wav[wav.len() - 2..], &[0x33, 0x33]);
        wav.extend([0, 0]);
        wav[4..8].copy_from_slice(&288000038u32.to_le_bytes());
        wav[40..44].copy_from_slice(&288000002u32.to_le_bytes());
        assert_eq!(duration(&wav), None);
    }
    #[test]
    fn five_minutes_keep_full_rate_and_filter_rejects_aliasing() {
        let n = 300 * 32000;
        let wav = finalize(vec![0; n + 44], n).unwrap();
        assert_eq!(duration(&wav), Some(300_000));
        assert_eq!(wav[8..40], FMT);
        let pcm = [0u8, 64, 0, 192].repeat(50);
        let down = half_rate(&pcm).unwrap();
        assert_eq!(down.len(), 144);
        assert!(down[54..134].iter().all(|x| *x == 0));
    }
    #[test]
    fn validates_header_and_length_without_opening_devices() {
        let mut wav = finalize(vec![0; 64044], 64000).unwrap();
        assert_eq!(duration(&wav), Some(2000));
        wav[24] = 1;
        assert_eq!(duration(&wav), None);
        assert!(finalize(vec![0; 644], 600).is_err());
        assert_eq!(duration(b"RIFF"), None);
    }
}
