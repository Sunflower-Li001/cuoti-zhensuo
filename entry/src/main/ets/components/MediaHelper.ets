export function getStudentMedia(caseId: string): Resource {
  if (caseId === 'lin') { return $r('app.media.student'); }
  if (caseId === 'zhou') { return $r('app.media.student_zhou'); }
  if (caseId === 'chen') { return $r('app.media.student_chen'); }
  return $r('app.media.student_an');
}
