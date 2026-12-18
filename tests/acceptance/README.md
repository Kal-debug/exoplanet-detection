# Acceptance tests

Tests here describe what "done" means for a task, in terms the owner can read.
They're written and reviewed by a person *before* any code for the task changes.
Sessions may not edit this folder (a deny rule blocks it), and CODEOWNERS flags any change to it in a pull request.

Put the tests in your project's test framework (for example `tests/acceptance/invoice-export.test.js`)
and make sure the project's test command, and so `scripts/check.sh`, runs them.
