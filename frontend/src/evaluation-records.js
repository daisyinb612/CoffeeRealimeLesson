import { sampleEvaluations } from './evaluation-data.js';
import { steps } from './rubric.js';

const dateTime = new Intl.DateTimeFormat('zh-CN', {
  timeZone: 'Asia/Shanghai', year: 'numeric', month: '2-digit', day: '2-digit',
  hour: '2-digit', minute: '2-digit', hourCycle: 'h23',
});

export function evaluationTime(stamp) {
  return Number.isFinite(stamp) ? dateTime.format(stamp) : '—';
}

export function evaluationPeople(record) {
  return [record.studentName || '未登记', record.assessorName || record.reviewer || '未登记'];
}

export function setupEvaluationRecords(readRecords, showDetails) {
  const student = document.querySelector('#filter-student');
  const assessor = document.querySelector('#filter-assessor');
  const body = document.querySelector('#evaluation-rows');
  const table = document.querySelector('#evaluation-table');
  const summary = document.querySelector('#evaluation-summary');

  function render() {
    const records = [...readRecords(), ...sampleEvaluations]
      .filter(record => (!student.value || record.studentId === student.value)
        && (!assessor.value || record.assessorId === assessor.value))
      .sort((a, b) => (b.submittedAt || 0) - (a.submittedAt || 0));
    body.replaceChildren();
    table.hidden = !records.length;
    const samples = records.filter(record => record.sample).length;
    summary.textContent = records.length
      ? `${records.length} 条评测 · ${records.length - samples} 条本机记录 · ${samples} 条模拟数据`
      : '没有符合筛选条件的评测。';
    for (const record of records) {
      const row = body.insertRow();
      const [studentName, assessorName] = evaluationPeople(record);
      const label = evaluationTime(record.submittedAt);
      const time = document.createElement('th');
      const details = document.createElement('button');
      time.scope = 'row';
      details.type = 'button';
      details.className = 'evaluation-link';
      details.textContent = label;
      details.setAttribute('aria-label', `查看${studentName}的评测明细，${label}`);
      details.onclick = () => showDetails(record);
      time.append(details);
      row.append(time);
      const passed = steps.filter(step => record.answers[step.id]?.result === 'pass').length;
      for (const value of [
        studentName, assessorName,
        `${passed} / ${steps.length}`,
        record.deviceId ? `Rokid ${record.deviceId}` : '—',
        '无录像',
        record.sample ? '模拟' : '本机',
      ]) row.insertCell().textContent = value;
    }
  }

  student.addEventListener('change', render);
  assessor.addEventListener('change', render);
  render();
  return render;
}
