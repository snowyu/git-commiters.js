# Security Policy

## Execution model

`git-commiters` runs `git` with `child_process.execFile` and an argument array. No shell is
involved, so the values taken from the caller (`gitDir`, `cwd`, `revisionRange`, `path`) are
passed to `git` as literal arguments and cannot be used to execute other commands.

Two rules follow from that model:

* `revisionRange` is passed to `git` as one argument and must be a revision, not an option.
  A value starting with `-` throws a `TypeError`.
* Only these `child_process` options are forwarded from the `options` object: `cwd`, `env`,
  `encoding`, `timeout`, `killSignal`, `maxBuffer`, `uid`, `gid`, `windowsHide`.
  A `shell` option in `options` is ignored. Note that a caller supplied `env` can still change
  `git` behaviour, so never build `env` from untrusted input.

If you pass values that come from an untrusted request, still validate them before use
(for example allow only known refs for `revisionRange`, and paths inside the repository for
`path`).

## Reporting a vulnerability

Report vulnerabilities privately at
<https://github.com/snowyu/git-commiters.js/security/advisories/new> rather than opening a public
issue. Published advisories are listed at
<https://github.com/snowyu/git-commiters.js/security/advisories>.
