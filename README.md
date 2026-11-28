## git-commiters [![npm](https://img.shields.io/npm/v/git-commiters.svg)](https://npmjs.org/package/git-commiters)

[![Build Status](https://img.shields.io/travis/snowyu/git-commiters.js/master.svg)](http://travis-ci.org/snowyu/git-commiters.js)
[![Code Climate](https://codeclimate.com/github/snowyu/git-commiters.js/badges/gpa.svg)](https://codeclimate.com/github/snowyu/git-commiters.js)
[![Test Coverage](https://codeclimate.com/github/snowyu/git-commiters.js/badges/coverage.svg)](https://codeclimate.com/github/snowyu/git-commiters.js/coverage)
[![downloads](https://img.shields.io/npm/dm/git-commiters.svg)](https://npmjs.org/package/git-commiters)
[![license](https://img.shields.io/npm/l/git-commiters.svg)](https://npmjs.org/package/git-commiters)

A [_Node.js_][nodejs] function module providing committers stats for your git repository.

Statistical summary of various infomation about git committer.

* list of the committers
* count of the committers
* count of commits via committers
* count of insertions via committers
* count of deletions via committers


## Usage

```js
var gitCommiters = require('git-commiters');

gitCommiters('.', function(err, result){
  if (err)
    console.log(err);
  else
    console.log(result);
});

```

## API

    gitCommiters = require('git-commiters')

* gitCommiters(options, callback): asynchronous get the stats infomation of the git committers
  * options *(String|Object)*: the git's working directory if it's string.
    * cwd *(String)*: the git's working directory.
    * gitDir *(String)*: the git directory(`.git`).
    * revisionRange *(String)*: Show only commits in the specified revision range.
      It defaults to `HEAD`. You can specify a branch too. More details to see [gitrevisions](http://git-scm.com/docs/gitrevisions)
      The value is passed to `git` as one single argument, so it must be a revision, not an option
      (a value starting with `-` throws a `TypeError`).
    * path *(String)*: list commiters only for the specified path(file). defaults to all.
      The value is passed to `git` as one single argument after `--`, shell metacharacters are
      not interpreted.
  * only these `child_process` options are forwarded from `options`: `cwd`, `env`, `encoding`,
    `timeout`, `killSignal`, `maxBuffer`, `uid`, `gid`, `windowsHide`. `shell` is ignored on purpose.

## Security

`git` is always executed with `child_process.execFile` and an argument array, never through a
shell. Values coming from user input (`gitDir`, `revisionRange`, `path`) are therefore passed to
`git` as literal arguments and cannot be used to run other commands.

Please report vulnerabilities privately via
[GitHub security advisories](https://github.com/snowyu/git-commiters.js/security/advisories/new)
instead of opening a public issue. See the
[published advisories](https://github.com/snowyu/git-commiters.js/security/advisories) for past reports.

[semver]: http://semver.org
[mocha]: http://mochajs.org/
[chai]: http://chaijs.com
[sinon]: http://sinonjs.org
[nodejs]: http://nodejs.org

## License

MIT
