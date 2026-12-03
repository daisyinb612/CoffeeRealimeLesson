import { readPlaybackMetrics } from './playback-metrics.js';

const $ = selector => document.querySelector(selector);
const page = $('#live-records');
const dateFilter = $('#live-date');
const deviceFilter = $('#live-filter');
const devices = ['0321', '0935'];
const timezone = 'Asia/Shanghai';
const dateFormat = new Intl.DateTimeFormat('sv-SE', { timeZone: timezone, year: 'numeric', month: '2-digit', day: '2-digit' });
const minuteFormat = new Intl.DateTimeFormat('zh-CN', { timeZone: timezone, hour: '2-digit', minute: '2-digit', hourCycle: 'h23' });
const timeFormat = new Intl.DateTimeFormat('zh-CN', { timeZone: timezone, hour: '2-digit', minute: '2-digit', second: '2-digit', hourCycle: 'h23' });
const momentFormat = new Intl.DateTimeFormat('zh-CN', { timeZone: timezone, month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', second: '2-digit', hourCycle: 'h23' });

let data;
let request;
let timer;
dateFilter.value = dateFormat.format(new Date());

function filtered(rows) {
  return rows.filter(row => deviceFilter.value === 'all' || row.device === deviceFilter.value);
}

function table(section, rows, emptyMessage) {
  const body = $(`#${section}-rows`);
  const replacement = document.createDocumentFragment();
  for (const [time, device, ...values] of rows) {
    const row = document.createElement('tr');
    const heading = document.createElement('th');
    heading.scope = 'row';
    heading.textContent = time;
    row.append(heading);
    for (const value of [`Rokid ${device}`, ...values]) row.insertCell().textContent = value;
    replacement.append(row);
  }
  body.replaceChildren(replacement);
  $(`#${section}-table`).hidden = !rows.length;
  $(`#${section}-state`).textContent = rows.length ? '' : emptyMessage;
}

function renderServer() {
  for (const device of devices) {
    const stream = data?.streams[device];
    const status = $(`#live-status-${device}`);
    status.dataset.online = Boolean(stream?.online);
    status.textContent = data ? (stream?.online ? '转播中' : '暂无画面') : '状态未更新';
    $(`#live-last-${device}`).textContent = stream ? `最近出片 ${momentFormat.format(stream.last)}` : '';
  }
  const rows = data?.date === dateFilter.value ? filtered(data.minutes) : [];
  table('live-data', rows.map(row => [
    `${minuteFormat.format(row.minute)} · ${timeFormat.format(row.first).slice(-2)}–${timeFormat.format(row.last).slice(-2)} 秒`,
    row.device, `${row.mbps.toFixed(2)} Mb/s`, row.pace == null ? '—' : `${row.pace.toFixed(2)}×`, `${row.seconds.toFixed(1)} 秒`,
  ]), data ? '这一天暂无所选设备的转播记录。' : '正在读取转播记录…');
}

function renderPlayback() {
  const records = readPlaybackMetrics().filter(record =>
    record && devices.includes(record.device) && Number.isFinite(record.time) && Number.isFinite(record.ms)
    && dateFormat.format(record.time) === dateFilter.value);
  table('live-playback', filtered(records).map(record => [
    timeFormat.format(record.time), record.device, `${(record.ms / 1000).toFixed(2)} 秒`,
  ]), '这一天暂无所选设备的首帧记录。');
}

async function refresh() {
  if (page.hidden || !dateFilter.value || !dateFilter.validity.valid) return;
  request?.abort();
  const current = new AbortController();
  request = current;
  try {
    const url = new URL(`${import.meta.env.BASE_URL}live-metrics.json`, location.origin);
    url.searchParams.set('date', dateFilter.value);
    const response = await fetch(url, { signal: current.signal });
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    const result = await response.json();
    if (request !== current) return;
    data = result;
    renderServer();
  } catch {
    if (current.signal.aborted) return;
    data = undefined;
    renderServer();
    $('#live-data-state').textContent = '转播记录暂时无法读取，页面会自动重试。';
  } finally {
    if (request === current) request = undefined;
  }
}

function showRecords() {
  clearInterval(timer);
  if (page.hidden) {
    request?.abort();
    return;
  }
  renderPlayback();
  refresh();
  timer = setInterval(refresh, 5000);
}

dateFilter.onchange = () => {
  renderPlayback();
  refresh();
};
deviceFilter.onchange = () => {
  renderServer();
  renderPlayback();
};
window.addEventListener('hashchange', showRecords);
window.addEventListener('coffee-playback-recorded', () => { if (!page.hidden) renderPlayback(); });
showRecords();
