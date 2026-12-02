import { steps } from './rubric.js';

// Each mock practice maps a failed step to its selected errotype numbers.
const students = [
  { name: '钱馨蕊', practices: [
    {2:[1], 3:[1,6], 4:[2], 5:[2], 6:[2,4], 9:[3], 10:[2], 11:[2]},
    {2:[4], 3:[1,6], 4:[2], 6:[2], 10:[1], 11:[2]},
    {3:[1,6], 4:[4], 6:[2], 8:[2]}
  ] },
  { name: '刘清心', practices: [
    {1:[1], 3:[1,6], 6:[2], 7:[1], 9:[1], 11:[2], 12:[1]},
    {3:[1,6], 7:[1], 9:[2], 12:[2]},
    {3:[1,6], 7:[2], 12:[1]}
  ] },
  { name: '袁宏涛', practices: [
    {2:[2], 3:[1,6], 5:[2], 6:[2], 8:[1], 10:[1], 11:[1,2], 13:[4]},
    {3:[1,6], 5:[2], 6:[2], 8:[1], 11:[2], 13:[1]},
    {5:[1], 8:[2], 13:[4]}
  ] },
  { name: '陈威寅', practices: [
    {3:[1,6], 4:[3], 6:[2], 11:[2]},
    {3:[1,7], 6:[4], 11:[2]},
    {3:[1], 6:[2]}
  ] }
];

const practices = students.flatMap(student => student.practices);
// Short axis labels follow the rubric order within each scoring step.
const axisLabels = [
  ['器具缺漏'],
  ['漏洗器具', '器具未擦干', '手未擦干', '用错抹布', '抹布乱扔'],
  ['冰量不足', '冰量过多', '徒手取冰', '水源错误', '接水飞溅', '水量不足', '水量过多'],
  ['手柄未清洁', '手柄未去皮', '接粉外撒', '粉重偏差'],
  ['布粉外溢', '布粉不均', '未布粉'],
  ['压粉外溢', '压粉不均', '压粉过重', '压粉过轻'],
  ['未空排水', '排水过久'], ['量杯未去皮', '接液未称重'],
  ['手柄未挂上', '手柄未挂紧', '萃取启动迟'],
  ['液重偏差', '接液外撒'], ['倒液外撒', '未搅拌'],
  ['摆盘缺件', '接待失礼'],
  ['漏洗工具', '工具未洗净', '工具未归位', '台面有粉渍', '抹布未清洁']
];

const frequencies = steps.flatMap(step => step.errors.map((error, index) => {
  const errorNumber = Number(error.id.replace('errotype_', ''));
  const count = practices.filter(practice => practice[step.id]?.includes(errorNumber)).length;
  return { step, error, label: axisLabels[step.id - 1][index], count };
}));
const tickSize = Math.max(1, Math.ceil(Math.max(...frequencies.map(item => item.count)) / 5));
const axisMax = tickSize * 5;
for (let tick = 0; tick <= axisMax; tick += tickSize) {
  const line = document.createElement('span');
  line.style.bottom = (100 * tick / axisMax) + '%';
  line.textContent = tick;
  document.querySelector('#frequency-grid').append(line);
}
const order = document.querySelector('#frequency-order');
const columns = document.querySelector('#frequency-columns');
const detail = document.querySelector('#frequency-detail');
const viewport = document.querySelector('.frequency-scroll');
const previousErrors = document.querySelector('#previous-errors');
const nextErrors = document.querySelector('#next-errors');

function updateRange() {
  if (!viewport.clientWidth || !columns.firstElementChild) return;
  const columnWidth = columns.firstElementChild.getBoundingClientRect().width;
  const visible = Math.round(viewport.clientWidth / columnWidth);
  const start = Math.min(Math.round(viewport.scrollLeft / columnWidth), frequencies.length - visible);
  document.querySelector('#error-range').textContent =
    (start + 1) + '–' + (start + visible) + ' / ' + frequencies.length + ' 项';
  previousErrors.disabled = viewport.scrollLeft < 1;
  nextErrors.disabled = viewport.scrollWidth - viewport.clientWidth - viewport.scrollLeft < 1;
}
previousErrors.onclick = () => viewport.scrollBy({ left: -viewport.clientWidth });
nextErrors.onclick = () => viewport.scrollBy({ left: viewport.clientWidth });
viewport.addEventListener('scroll', updateRange);
new ResizeObserver(updateRange).observe(viewport);

function renderFrequencyChart() {
  const items = order.value === 'frequency'
    ? [...frequencies].sort((a, b) => b.count - a.count)
    : frequencies;
  columns.replaceChildren();
  detail.textContent = '选择柱子可查看完整错误类型。';
  for (const { step, error, label, count } of items) {
    const column = document.createElement('button');
    column.type = 'button';
    column.className = 'frequency-column';
    column.style.setProperty('--bar-height', (100 * count / axisMax) + '%');
    column.innerHTML = '<span class="bar-area"><span class="bar-fill"><b></b></span></span><span class="bar-label"></span>';
    column.querySelector('b').textContent = count;
    column.querySelector('.bar-label').textContent = label;
    column.title = '评分点 ' + step.id + ' · ' + error.id + ' · ' + error.text + ' · ' + count + ' 次';
    column.setAttribute('aria-label', column.title);
    const showDetail = () => { detail.textContent = column.title; };
    column.onfocus = column.onclick = column.onpointerenter = showDetail;
    columns.append(column);
  }
  viewport.scrollLeft = 0;
  updateRange();
}
document.querySelector('#frequency-sample').textContent =
  students.length + ' 名学生 · ' + practices.length + ' 次模拟实操 · ' + frequencies.length + ' 种错误类型';
order.onchange = renderFrequencyChart;
renderFrequencyChart();

const viewButtons = document.querySelectorAll('.trend-switch button');
for (const button of viewButtons) {
  button.onclick = () => {
    for (const option of viewButtons) {
      const selected = option === button;
      option.setAttribute('aria-pressed', String(selected));
      document.getElementById(option.getAttribute('aria-controls')).hidden = !selected;
    }
    document.querySelector('.student-picker').hidden = document.querySelector('#individual').hidden;
  };
}

const picker = document.querySelector('#student');
for (const [index, student] of students.entries()) {
  picker.add(new Option(student.name, index));
}

function renderHistory() {
  const { name, practices } = students[picker.selectedIndex];
  const table = document.querySelector('.matrix');
  table.caption.textContent = name + '的历次实操评分';
  table.tHead.innerHTML = '<tr><th scope="col">评分点</th>' +
    practices.map((_, i) => '<th scope="col">第 ' + (i + 1) + ' 次</th>').join('') + '</tr>';
  const body = table.tBodies[0];
  body.replaceChildren();
  for (const step of steps) {
    const row = body.insertRow();
    const heading = document.createElement('th');
    heading.scope = 'row';
    heading.innerHTML = '<span class="number">' + String(step.id).padStart(2, '0') + '</span>';
    heading.append(step.label);
    row.append(heading);
    for (const failures of practices) {
      const failed = Boolean(failures[step.id]?.length);
      const label = failed ? '不通过' : '通过';
      row.insertCell().innerHTML = '<span class="tile ' + (failed ? 'failed' : 'passed') +
        '" aria-hidden="true">' + (failed ? '×' : '✓') + '</span><span class="sr-only">' + label + '</span>';
    }
  }
  table.tFoot.innerHTML = '<tr><th scope="row">通过项数</th>' +
    practices.map(failures => '<td>' + (steps.length - Object.keys(failures).length) + ' / ' + steps.length + '</td>').join('') + '</tr>';
}
picker.addEventListener('change', renderHistory);
renderHistory();

const drawer = document.querySelector('#navigation');
const toggle = document.querySelector('#menu-toggle');
toggle.onclick = () => {
  drawer.showModal();
  toggle.setAttribute('aria-expanded', 'true');
  drawer.querySelector('[aria-current]').focus();
};
drawer.onclose = () => toggle.setAttribute('aria-expanded', 'false');
document.querySelector('#close-nav').onclick = () => drawer.close();
drawer.onclick = event => {
  if (event.target.closest('a') || (event.target === drawer && event.clientX >= drawer.getBoundingClientRect().right)) drawer.close();
};

function showPage() {
  const page = location.hash === '#trends' ? 'trends' : 'workspace';
  for (const link of drawer.querySelectorAll('a')) {
    const id = link.hash.slice(1);
    document.getElementById(id).hidden = page !== id;
    if (id === page) link.setAttribute('aria-current', 'page');
    else link.removeAttribute('aria-current');
  }
  window.scrollTo(0, 0);
}
window.addEventListener('hashchange', showPage);
showPage();
