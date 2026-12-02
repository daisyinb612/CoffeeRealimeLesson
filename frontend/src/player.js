const video = document.querySelector('#video');
const mjpeg = document.querySelector('#mjpeg');
const empty = document.querySelector('#video-empty');
const status = document.querySelector('#video-state');
let hls, generation = 0;

function message(text) { status.textContent = text; }
export function stopVideo() {
  generation++;
  mjpeg.onload = mjpeg.onerror = null;
  mjpeg.removeAttribute('src');
  mjpeg.hidden = true;
  hls?.destroy();
  hls = undefined;
  video.onplaying = video.onerror = null;
  video.pause();
  video.removeAttribute('src');
  video.load();
  video.hidden = true;
  empty.hidden = false;
  message('');
}
export async function connectVideo(url) {
  stopVideo();
  if (!url) return;
  const attempt = generation;
  empty.hidden = true;
  const address = new URL(url, location.href);
  if ((address.port === '8080' && address.pathname === '/') || /\.mjp(?:e?g)?$/i.test(address.pathname)) {
    mjpeg.hidden = false;
    mjpeg.onload = () => message('');
    mjpeg.onerror = () => message('无法读取眼镜画面，请检查 Wi-Fi、地址和眼镜的取流状态。');
    mjpeg.src = address.href;
    return;
  }
  video.hidden = false;
  message('正在连接视频源…');
  video.onplaying = () => message('');
  video.onerror = () => message('视频无法播放，请检查转发地址、视频格式及跨域设置。');
  const isHls = /\.m3u8(?:$|[?#])/i.test(url);
  if (isHls && !video.canPlayType('application/vnd.apple.mpegurl')) {
    try {
      const { default: Hls } = await import('hls.js');
      if (attempt !== generation) return;
      if (!Hls.isSupported()) { message('当前浏览器不支持此 HLS 流。'); return; }
      hls = new Hls();
      hls.on(Hls.Events.ERROR, (_, event) => {
        if (event.fatal) message('直播连接失败，请检查地址和服务器跨域设置后重新连接。');
      });
      hls.loadSource(url);
      hls.attachMedia(video);
    } catch { if (attempt === generation) message('播放器加载失败，请重新连接。'); return; }
  } else {
    video.src = url;
  }
  try { await video.play(); }
  catch (error) {
    if (attempt === generation && error.name === 'NotAllowedError') message('请点按播放开始观看。');
  }
}
