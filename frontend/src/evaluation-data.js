import { steps } from './rubric.js';

// Each practice maps a failed step to its selected errotype numbers.
export const students = [
  { id: 'student-01', name: '钱馨蕊', practices: [
    {2:[1], 3:[1,6], 4:[2], 5:[2], 6:[2,4], 9:[3], 10:[2], 11:[2]},
    {2:[4], 3:[1,6], 4:[2], 6:[2], 10:[1], 11:[2]},
    {3:[1,6], 4:[4], 6:[2], 8:[2]}
  ] },
  { id: 'student-02', name: '刘清心', practices: [
    {1:[1], 3:[1,6], 6:[2], 7:[1], 9:[1], 11:[2], 12:[1]},
    {3:[1,6], 7:[1], 9:[2], 12:[2]},
    {3:[1,6], 7:[2], 12:[1]}
  ] },
  { id: 'student-03', name: '袁宏涛', practices: [
    {2:[2], 3:[1,6], 5:[2], 6:[2], 8:[1], 10:[1], 11:[1,2], 13:[4]},
    {3:[1,6], 5:[2], 6:[2], 8:[1], 11:[2], 13:[1]},
    {5:[1], 8:[2], 13:[4]}
  ] },
  { id: 'student-04', name: '陈威寅', practices: [
    {3:[1,6], 4:[3], 6:[2], 11:[2]},
    {3:[1,7], 6:[4], 11:[2]},
    {3:[1], 6:[2]}
  ] }
];

export const sampleEvaluations = students.flatMap((student, studentIndex) =>
  student.practices.map((failures, practiceIndex) => {
    const assessor = students[(studentIndex + practiceIndex + 1) % students.length];
    return {
      id: `sample-${student.id}-${practiceIndex + 1}`,
      studentId: student.id,
      studentName: student.name,
      assessorId: assessor.id,
      assessorName: assessor.name,
      deviceId: studentIndex % 2 ? '0935' : '0321',
      submittedAt: Date.UTC(2026, 10, 24 + 3 * practiceIndex, 2, 15 * studentIndex),
      sample: true,
      answers: Object.fromEntries(steps.map(step => {
        const failed = failures[step.id];
        return [step.id, {
          result: failed ? 'fail' : 'pass',
          errors: failed ? failed.map(number => `errotype_${number}`) : [],
        }];
      })),
    };
  })
);
