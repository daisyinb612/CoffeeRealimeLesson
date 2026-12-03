import './history.js';
import './live-records.js';
import { steps } from './rubric.js';
import { connectDeviceVideo } from './player.js';
import { students } from './evaluation-data.js';
import { evaluationPeople, evaluationTime, setupEvaluationRecords } from './evaluation-records.js';

const $ = selector => document.querySelector(selector);
const sheet = $('#sheet');
const sheetBody = $('#sheet-body');
// An already-open reviewer tab keeps its draft. New visits share this browser's guest records.
const previousReviewer = sessionStorage.getItem('coffee-review.user');
const key = kind => previousReviewer
  ? 'coffee-review.' + kind + '.' + previousReviewer
  : 'coffee-review.guest.' + kind;

const recordPrefix = key('records') + '.';
function readLocal(storageKey) {
  try {
    return JSON.parse(localStorage.getItem(storageKey));
  } catch {
    return null;
  }
}

function readRecords() {
  const legacy = readLocal(key('records'));
  const records = Array.isArray(legacy) ? legacy.filter(record => record?.answers) : [];
  try {
    for (const storageKey of Object.keys(localStorage)) {
      if (!storageKey.startsWith(recordPrefix)) continue;
      const record = readLocal(storageKey);
      if (record?.answers) records.push(record);
    }
  } catch {
    // Storage can be restricted by browser settings.
  }
  return records;
}

const fresh = () => ({ answers: {}, startedAt: null });
const draftKey = key('draft');
const storedDraft = readLocal(draftKey);
let draft = storedDraft?.answers && !readRecords().some(record =>
  storedDraft.id ? record.id === storedDraft.id : record.startedAt === storedDraft.startedAt
) ? storedDraft : fresh();
// Earlier versions created an empty timestamped draft after submission.
if (!draft.active && !Object.keys(draft.answers).length) draft.startedAt = null;

const studentList = $('#evaluation-student');
const assessorList = $('#evaluation-assessor');
function populateParticipants(select, filter, participants, savedId) {
  for (const { id, name } of participants) {
    select.add(new Option(name, id));
    filter.add(new Option(name, id));
  }
  if (participants.some(person => person.id === savedId)) select.value = savedId;
}

populateParticipants(studentList, $('#filter-student'), students, draft.studentId || sessionStorage.getItem(key('student')));
populateParticipants(assessorList, $('#filter-assessor'), students, draft.assessorId || sessionStorage.getItem(key('assessor')));
studentList.onchange = () => sessionStorage.setItem(key('student'), studentList.value);
assessorList.onchange = () => sessionStorage.setItem(key('assessor'), assessorList.value);

const deviceList = $('#live-device');
const requestedDevice = new URLSearchParams(location.search).get('device');
const savedSource = sessionStorage.getItem(key('source'));
const savedDevice = draft.deviceId || requestedDevice || sessionStorage.getItem(key('device'))
  || savedSource?.match(/\/rokid-(\d+)\.m3u8(?:[?#]|$)/)?.[1];
if (Array.from(deviceList.options).some(option => option.value === savedDevice)) {
  deviceList.value = savedDevice;
}
deviceList.onchange = () => {
  sessionStorage.setItem(key('device'), deviceList.value);
  if (liveRequested) startLive();
};
let liveRequested = false;
function startLive() {
  liveRequested = true;
  $('#start-live').textContent = '重新连接直播';
  connectDeviceVideo(deviceList.value);
}
$('#start-live').onclick = startLive;
if (requestedDevice === deviceList.value) startLive();
const toggleLive = $('#toggle-live');
toggleLive.onclick = () => {
  const screen = $('#live-screen');
  screen.hidden = !screen.hidden;
  $('#collapsed-device').hidden = !screen.hidden;
  $('#collapsed-device').textContent = `Rokid ${deviceList.value}`;
  toggleLive.closest('.desk').classList.toggle('live-collapsed', screen.hidden);
  toggleLive.setAttribute('aria-expanded', String(!screen.hidden));
  toggleLive.textContent = screen.hidden ? '展开直播' : '收起直播';
};

const reviewActive = () => Boolean(draft.startedAt && draft.studentId && draft.deviceId
  && students.some(person => person.id === draft.assessorId));
function startReview() {
  if (reviewActive() || !studentList.reportValidity() || !assessorList.reportValidity()) return;
  const student = students.find(person => person.id === studentList.value);
  const assessor = students.find(person => person.id === assessorList.value);
  const startedAt = draft.startedAt || Date.now();
  draft = {
    ...draft, startedAt, active: true,
    id: draft.id ?? crypto.randomUUID?.() ?? `${startedAt}-${crypto.getRandomValues(new Uint32Array(2)).join('-')}`,
    studentId: student.id, studentName: student.name,
    assessorId: assessor.id, assessorName: assessor.name,
    deviceId: deviceList.value,
  };
  save();
  renderChecklist();
  $('#steps .choice').focus({ preventScroll: true });
}
$('#start-review').onclick = startReview;
const completed = answer => answer?.result === 'pass' || (answer?.result === 'fail' && answer.errors?.length > 0);
const count = () => steps.filter(step => completed(draft.answers[step.id])).length;
function button(label, className, handler) {
  const b = document.createElement('button');
  b.textContent = label; b.className = className; b.onclick = handler;
  return b;
}
function save() {
  try {
    localStorage.setItem(draftKey, JSON.stringify(draft));
    $('#save-state').textContent = draft.startedAt ? '评测进行中，草稿已保存在此浏览器。' : '尚未开始评测';
    return true;
  } catch { $('#save-state').textContent = '本地存储不可用，评分未保存。'; return false; }
}
function modal(title) {
  $('#sheet-title').textContent = title;
  sheetBody.replaceChildren();
  if (!sheet.open) sheet.showModal();
}
$('#close').onclick = () => sheet.close();
function renderChecklist() {
  const list = $('#steps');
  list.replaceChildren();
  const active = reviewActive();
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
      choice.disabled = !active;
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
    box.type = 'checkbox'; box.value = reason.id; box.checked = Boolean(answer.errors?.includes(reason.id));
    box.disabled = !reviewActive();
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
  const active = reviewActive();
  $('#progress').max = steps.length;
  $('#progress').value = total;
  $('#progress-label').textContent = total + ' / ' + steps.length + ' 已评';
  $('#start-review').hidden = active;
  $('#start-review').textContent = draft.startedAt ? '继续评测' : '开始评测';
  $('#cancel-review').hidden = !draft.startedAt;
  $('#submit-review').hidden = !active;
  $('#submit-review').disabled = !active || total !== steps.length;
  studentList.disabled = assessorList.disabled = deviceList.disabled = active;
}
$('#submit-review').onclick = confirmReview;
$('#cancel-review').onclick = () => {
  modal('取消本次评测');
  const text = document.createElement('p');
  text.textContent = '取消后，本次未提交的评分会被清除。';
  sheetBody.append(text, button('确认取消评测', 'quiet submit', () => {
    const current = draft;
    draft = fresh();
    if (!save()) {
      draft = current;
      $('#sheet-title').textContent = '取消失败，请重试';
      return;
    }
    renderChecklist();
    sheet.close();
    $('#start-review').focus({ preventScroll: true });
  }));
};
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
    if (answer?.errors?.length) {
      const reason = document.createElement('small');
      reason.textContent = step.errors.filter(e => answer.errors.includes(e.id)).map(e => e.text).join('、');
      el.append(reason);
    }
    sheetBody.append(el);
  }
}
function showEvaluation(record, title) {
  modal(title);
  const description = document.createElement('p');
  const [student, assessor] = evaluationPeople(record);
  description.className = 'evaluation-detail muted';
  description.textContent = [
    `考生 ${student}`, `考评员 ${assessor}`,
    record.deviceId && `Rokid ${record.deviceId}`,
    record.submittedAt && `${evaluationTime(record.submittedAt)}（北京）`,
    record.sample && '模拟结果',
  ].filter(Boolean).join(' · ');
  sheetBody.append(description);
  rows(record.answers);
}

const renderEvaluationRecords = setupEvaluationRecords(readRecords, record => showEvaluation(record, '评测明细'));
window.addEventListener('storage', event => {
  const changed = event.key;
  if (changed === null || changed === key('records') || changed.startsWith(recordPrefix)) renderEvaluationRecords();
});

function confirmReview() {
  if (!reviewActive() || count() !== steps.length) return;
  showEvaluation(draft, '核对评分结果');
  sheetBody.append(button('提交本次评分', 'primary submit', () => {
    const record = { ...draft, submittedAt: Date.now() };
    try {
      localStorage.setItem(recordPrefix + record.id, JSON.stringify(record));
    } catch {
      $('#sheet-title').textContent = '保存失败，请重试';
      return;
    }
    draft = fresh();
    save();
    renderChecklist();
    renderEvaluationRecords();
    modal('评分已保存');
    sheetBody.append('本次评分已保存在此浏览器。', button('查看评测记录', 'primary submit', () => {
      $('#filter-student').value = $('#filter-assessor').value = '';
      renderEvaluationRecords();
      sheet.close();
      location.hash = 'evaluation-records';
    }));
  }));
}
$('#save-state').textContent = reviewActive() ? '评测进行中，草稿已保存在此浏览器。'
  : draft.startedAt ? '请确认考生和考评员，以继续已有草稿。' : '尚未开始评测';
renderChecklist();
