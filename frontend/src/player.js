import { measureFirstFrame } from './playback-metrics.js';

const video = document.querySelector('#video');
const empty = document.querySelector('#video-empty');
const status = document.querySelector('#video-state');
const srsBase = (import.meta.env.VITE_SRS_BASE_URL?.trim() || import.meta.env.BASE_URL).replace(/\/+$/, '');
let player, fallbackTimer, generation = 0;

function message(text) { status.textContent = text; }
function stopVideo() {
  generation++;
  clearTimeout(fallbackTimer);
  fallbackTimer = undefined;
  video.onplaying = video.onwaiting = video.onerror = null;
  player?.destroy();
  player = undefined;
  video.pause();
  video.removeAttribute('src');
  video.load();
  video.hidden = true;
  empty.hidden = false;
  message('');
}
export function connectDeviceVideo(device) {
  const hlsOnly = new URLSearchParams(location.search).get('format') === 'hls';
  return connectVideo(`${srsBase}/live/rokid-${device}`, hlsOnly, measureFirstFrame(device));
}

async function connectVideo(url, hlsOnly, recordFirstFrame) {
  stopVideo();
  const attempt = generation;
  const unavailable = (reason = '等待 HLS 画面超时') => {
    if (attempt !== generation) return;
    stopVideo();
    message(`${reason}，请点重新连接。`);
  };
  const hlsTimeout = () => unavailable();
  const useHls = () => {
    if (attempt === generation) connectVideo(url, true, recordFirstFrame);
  };
  const waitForVideo = (fallback, timeout) => {
    const startTimer = () => {
      if (fallbackTimer !== undefined) return;
      fallbackTimer = setTimeout(fallback, timeout);
    };
    startTimer();
    video.onwaiting = startTimer;
  };
  empty.hidden = true;
  video.hidden = false;
  message('正在连接直播…');
  const play = () => {
    video.play().catch(error => {
      if (attempt === generation && error.name === 'NotAllowedError') {
        clearTimeout(fallbackTimer);
        fallbackTimer = undefined;
        message('请点按播放开始观看。');
      }
    });
  };
  let waitingForFirstFrame = true;
  video.onplaying = () => {
    clearTimeout(fallbackTimer);
    fallbackTimer = undefined;
    message('');
    if (!waitingForFirstFrame) return;
    waitingForFirstFrame = false;
    if (video.requestVideoFrameCallback) {
      video.requestVideoFrameCallback(() => {
        if (attempt === generation) recordFirstFrame();
      });
    } else {
      recordFirstFrame();
    }
  };
  video.onerror = () => unavailable('浏览器无法播放 HLS 视频');
  if (video.canPlayType('application/vnd.apple.mpegurl')) {
    waitForVideo(hlsTimeout, 8000);
    video.src = `${url}.m3u8`;
    play();
    return;
  }
  if (!hlsOnly) {
    try {
      const { default: mpegts } = await import('mpegts.js');
      if (attempt !== generation) return;
      if (mpegts.getFeatureList().mseLivePlayback) {
        player = mpegts.createPlayer({ type: 'flv', isLive: true, url: `${url}.flv` }, {
          enableStashBuffer: false,
          liveBufferLatencyChasing: true,
        });
        player.on(mpegts.Events.ERROR, useHls);
        player.on(mpegts.Events.LOADING_COMPLETE, useHls);
        video.onerror = useHls;
        waitForVideo(useHls, 4000);
        player.attachMediaElement(video);
        player.load();
        play();
        return;
      }
    } catch {
      useHls();
      return;
    }
  }
  try {
    waitForVideo(hlsTimeout, 8000);
    const { default: Hls } = await import('hls.js');
    if (attempt !== generation) return;
    if (!Hls.isSupported()) {
      stopVideo();
      message('当前浏览器无法解码这路视频。');
      return;
    }
    player = new Hls();
    player.on(Hls.Events.MANIFEST_PARSED, play);
    player.on(Hls.Events.ERROR, (_, event) => {
      if (event.fatal) {
        const code = event.response?.code;
        if (code === 404) unavailable('这台眼镜的直播暂未上线');
        else if (event.type === Hls.ErrorTypes.NETWORK_ERROR) unavailable('HLS 视频请求失败');
        else unavailable('浏览器无法播放 HLS 视频');
      }
    });
    player.loadSource(`${url}.m3u8`);
    player.attachMedia(video);
  } catch {
    unavailable('HLS 播放器加载失败');
  }
}
