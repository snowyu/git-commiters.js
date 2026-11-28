execFile            = require('child_process').execFile
isRepositoryExists  = require './is-repository-exists'
isString            = require 'util-ex/lib/is/type/string'

'use strict'

gitOptions  = ['--pretty=%an %ae', '--no-merges', '--shortstat']

# child_process options we forward. `shell` is deliberately excluded so that
# user input can never be handed over to a shell.
safeOptions = ['cwd', 'env', 'encoding', 'timeout', 'killSignal', 'maxBuffer',
  'uid', 'gid', 'windowsHide']

isSafeRevision = (s) ->
  s.indexOf("\0") < 0 and s.charAt(0) isnt '-'

module.exports = (aOptions, done)->
  aOptions  = cwd: aOptions if isString(aOptions)
  if aOptions
    revRange  = aOptions.revisionRange
    path      = aOptions.path

  args      = []
  gitDir    = isRepositoryExists aOptions
  args.push "--git-dir=#{gitDir}" if gitDir
  args.push 'log'
  args.push gitOptions...

  if isString revRange
    revRange = revRange.trim()
    if revRange
      if not isSafeRevision revRange
        throw new TypeError 'invalid revisionRange "' + (revRange) + '"'
      args.push revRange

  if path
    args.push '--'
    args.push path

  opts = {}
  if aOptions
    for key in safeOptions
      opts[key] = aOptions[key] if aOptions[key]?

  execFile 'git', args, opts, (err, stdout, stderr) ->
    if err
      err.stdout  = stdout
      err.stderr  = stderr
    done err, stdout
    return
  return
