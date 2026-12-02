import './history.js';
import { steps } from './rubric.js';
import { connectVideo } from './player.js';

const $ = selector => document.querySelector(selector);
const sheet = $('#sheet');
const sheetBody = $('#sheet-body');
const defaultSource = import.meta.env.VITE_STREAM_URL || '';
const srsBase = import.meta.env.VITE_SRS_BASE_URL?.trim();
// An already-open reviewer tab keeps its draft. New visits share this browser's guest records.
const previousReviewer = sessionStorage.getItem('coffee-review.user');
const key = kind => previousReviewer
  ? 'coffee-review.' + kind + '.' + previousReviewer
  : 'coffee-review.guest.' + kind;
const deviceList = $('#live-device');
let savedSource = sessionStorage.getItem(key('source'));
if (srsBase) {
  const base = srsBase.replace(/\/+$/, '');
  for (const option of deviceList.options) {
    const relayUrl = base + option.dataset.relayPath;
    if (savedSource === option.value) savedSource = relayUrl;
    option.value = relayUrl;
  }
}
function selectSource(url) {
  let custom = deviceList.querySelector('[data-custom]');
  if (!Array.from(deviceList.options).some(option => option.value === url)) {
    if (!custom) {
      custom = new Option();
      custom.dataset.custom = '';
      deviceList.add(custom);
    }
    custom.textContent = '自定义 · ' + url;
    custom.value = url;
  }
  deviceList.value = url;
}
selectSource(savedSource || defaultSource || deviceList.value);
function useSource(url) {
  selectSource(url);
  sessionStorage.setItem(key('source'), url);
  if (liveRequested) startLive(url);
}
deviceList.onchange = () => useSource(deviceList.value);
const fresh = () => ({ answers: {}, startedAt: null });
let draft = JSON.parse(localStorage.getItem(key('draft')) || 'null') || fresh();
// Earlier versions created an empty timestamped draft after submission.
if (!draft.active && !Object.keys(draft.answers).length) draft.startedAt = null;
let liveRequested = false;
function startLive(url) {
  liveRequested = true;
  if (!url) { $('#source').click(); return; }
  $('#start-live').textContent = '重新连接直播';
  connectVideo(url);
}
$('#start-live').onclick = () => startLive(deviceList.value);
$('#start-review').onclick = () => {
  draft.startedAt = Date.now();
  draft.active = true;
  save();
  renderChecklist();
};
const completed = answer => answer?.result === 'pass' || (answer?.result === 'fail' && answer.errors.length > 0);
const count = () => steps.filter(step => completed(draft.answers[step.id])).length;
const formatTime = stamp => new Date(stamp).toLocaleString('zh-CN', { hour12: false });
const readRecords = () => JSON.parse(localStorage.getItem(key('records')) || '[]');
function button(label, className, handler) {
  const b = document.createElement('button');
  b.textContent = label; b.className = className; b.onclick = handler;
  return b;
}
function save() {
  try {
    localStorage.setItem(key('draft'), JSON.stringify(draft));
    $('#save-state').textContent = '草稿已保存在此浏览器';
    return true;
  } catch { $('#save-state').textContent = '本地存储不可用，评分未保存。'; return false; }
}
function modal(title) {
  $('#sheet-title').textContent = title;
  sheetBody.replaceChildren();
  if (!sheet.open) sheet.showModal();
}
$('#close').onclick = () => sheet.close();
$('#source').onclick = () => {
  modal('设置视频源');
  sheetBody.innerHTML = '<form><label>视频流地址<input type="url" placeholder="http://眼镜IP:8080/" required></label><p class="muted">眼镜直连请填 http://眼镜IP:8080/，也支持 HLS（.m3u8）和普通视频地址。</p><p role="alert" class="error"></p><button class="primary">保存视频源</button></form>';
  const input = sheetBody.querySelector('input');
  input.value = deviceList.value;
  sheetBody.querySelector('form').onsubmit = event => {
    event.preventDefault();
    const url = new URL(input.value);
    if (!['http:', 'https:'].includes(url.protocol)) {
      sheetBody.querySelector('.error').textContent = '请填写 HTTP 或 HTTPS 地址。'; return;
    }
    useSource(url.href);
    sheet.close();
  };
};
function renderChecklist() {
  const list = $('#steps');
  list.replaceChildren();
  let group;
  for (const step of steps) {
    if (group !== step.group) {
      group = step.group;
      const heading = document.createElement('h3');
      heading.className = 'group-title';
      heading.textContent = group;
      list.append(heading);
    }
    const row = document.createElement('article');
    row.className = 'step-row';
    row.dataset.step = step.id;
    row.innerHTML = '<span class="number"></span><h4></h4><div class="choices" role="group"></div><div class="reasons"></div>';
    row.querySelector('.number').textContent = String(step.id).padStart(2, '0');
    row.querySelector('h4').textContent = step.label;
    row.querySelector('.choices').setAttribute('aria-label', '步骤 ' + step.id + ' 评分');
    for (const [result, label] of [['pass', '通过'], ['fail', '不通过']]) {
      const choice = button(label, 'choice ' + result, () => {
        if (draft.answers[step.id]?.result === result) return;
        draft.answers[step.id] = { result, errors: [] };
        save(); updateRow(row, step); updateProgress();
      });
      choice.disabled = !draft.startedAt;
      row.querySelector('.choices').append(choice);
    }
    updateRow(row, step);
    list.append(row);
  }
  list.scrollTop = 0;
  updateProgress();
}
function updateRow(row, step) {
  const answer = draft.answers[step.id];
  for (const choice of row.querySelectorAll('.choice')) {
    choice.setAttribute('aria-pressed', String(Boolean(answer && choice.classList.contains(answer.result))));
  }
  const reasons = row.querySelector('.reasons');
  reasons.replaceChildren();
  if (answer?.result !== 'fail') return;
  const field = document.createElement('fieldset');
  field.innerHTML = '<legend>错误类型 <small>至少选一项，可多选</small></legend>';
  for (const reason of step.errors) {
    const label = document.createElement('label'), box = document.createElement('input');
    box.type = 'checkbox'; box.value = reason.id; box.checked = answer.errors.includes(reason.id);
    box.onchange = () => {
      answer.errors = Array.from(field.querySelectorAll(':checked'), item => item.value);
      save(); updateProgress();
    };
    label.append(box, reason.text); field.append(label);
  }
  reasons.append(field);
}
function updateProgress() {
  const total = count();
  $('#progress').max = steps.length;
  $('#progress').value = total;
  $('#progress-label').textContent = total + ' / ' + steps.length + ' 已评';
  $('#start-review').hidden = Boolean(draft.startedAt);
  $('#submit-review').hidden = !draft.startedAt;
  if (!draft.startedAt) $('#save-state').textContent = '尚未开始评测';
  $('#submit-review').disabled = total !== steps.length;
}
$('#submit-review').onclick = confirmReview;
function resultLabel(answer) {
  if (!answer) return '待评';
  if (!completed(answer)) return '待选错误';
  return answer.result === 'pass' ? '通过' : '不通过';
}
function rows(answers) {
  for (const step of steps) {
    const answer = answers[step.id];
    const el = document.createElement('div');
    el.className = 'review-row';
    const text = document.createElement('span'), tag = document.createElement('b');
    text.textContent = step.id + '. ' + step.label;
    tag.textContent = resultLabel(answer); tag.className = completed(answer) ? answer.result : '';
    el.append(text, tag);
    if (answer?.errors.length) {
      const reason = document.createElement('small');
      reason.textContent = step.errors.filter(e => answer.errors.includes(e.id)).map(e => e.text).join('、');
      el.append(reason);
    }
    sheetBody.append(el);
  }
}
function confirmReview() {
  modal('核对评分结果'); rows(draft.answers);
  sheetBody.append(button('提交本次评分', 'primary submit', () => {
    const record = { ...draft, reviewer: previousReviewer || '访客', submittedAt: Date.now() };
    try {
      const records = readRecords().filter(r => r.startedAt !== record.startedAt);
      localStorage.setItem(key('records'), JSON.stringify([record, ...records]));
      draft = fresh(); save(); renderChecklist(); modal('评分已保存');
      sheetBody.textContent = '本次评分已保存，可在评分记录中查看。';
    } catch { $('#sheet-title').textContent = '保存失败，请重试'; }
  }));
}
$('#records').onclick = () => {
  modal('评分记录'); const records = readRecords();
  if (!records.length) { sheetBody.textContent = '暂无已提交的评分。'; return; }
  for (const record of records) {
    const passes = Object.values(record.answers).filter(a => a.result === 'pass').length;
    sheetBody.append(button(formatTime(record.submittedAt) + ' · ' + passes + ' 项通过', 'review-row', () => {
      modal('评分记录 · ' + record.reviewer); rows(record.answers);
    }));
  }
};
$('#save-state').textContent = '评分保存在此浏览器';
renderChecklist();
