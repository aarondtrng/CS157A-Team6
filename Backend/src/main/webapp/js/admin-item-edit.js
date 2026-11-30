// Admin "Edit item" page: live character counts, an "unsaved changes" note, and a leave-page warning
// while there are unsaved edits. The form works the same without JavaScript.
(function () {
  var form = document.querySelector('.post-form');
  if (!form) return;

  document.querySelectorAll('[data-count-for]').forEach(function (counter) {
    var field = document.getElementById(counter.getAttribute('data-count-for'));
    if (!field) return;
    var max = parseInt(field.getAttribute('maxlength'), 10);
    function update() {
      var len = field.value.length;
      counter.textContent = len + ' / ' + max;
      counter.classList.toggle('is-near', len >= max * 0.9);
    }
    field.addEventListener('input', update);
    update();
  });

  var initial = new FormData(form);
  var note = document.getElementById('unsaved-note');
  var submitting = false;

  function isDirty() {
    var now = new FormData(form);
    for (var pair of now.entries()) {
      if (initial.get(pair[0]) !== pair[1]) return true;
    }
    return false;
  }

  function refresh() {
    if (note) note.hidden = !isDirty();
  }

  form.addEventListener('input', refresh);
  form.addEventListener('change', refresh);
  form.addEventListener('submit', function () { submitting = true; });
  window.addEventListener('beforeunload', function (e) {
    if (!submitting && isDirty()) {
      e.preventDefault();
      e.returnValue = '';
    }
  });
})();
