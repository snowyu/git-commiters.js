chai            = require 'chai'
sinon           = require 'sinon'
sinonChai       = require 'sinon-chai'
should          = chai.should()
expect          = chai.expect
assert          = chai.assert
chai.use(sinonChai)

fs              = require 'fs'
os              = require 'os'
pathLib         = require 'path'
gitLog          = require '../src/git-log'

gitDir          = __dirname + '/fixtures/git.git'

marker = (name) ->
  pathLib.join os.tmpdir(), "git-commiters-#{name}-#{process.pid}-#{Date.now()}"

copyDir = (from, to) ->
  fs.mkdirSync to, recursive: true
  for entry in fs.readdirSync from
    src = pathLib.join from, entry
    dst = pathLib.join to, entry
    if fs.statSync(src).isDirectory() then copyDir src, dst
    else fs.writeFileSync dst, fs.readFileSync src
  return

describe 'git-log command injection (GHSA-mcgm-f6fw-qr35)', ->
  created = []
  markerFor = (name) ->
    m = marker name
    created.push m
    m

  afterEach ->
    for m in created
      try fs.unlinkSync m
      m
    created = []

  describe 'revisionRange', ->
    it 'must not run $(...) command substitution', (done) ->
      m = markerFor 'rr-subst'
      payload = "HEAD --max-count=1 $(touch #{m})"
      gitLog gitDir: gitDir, revisionRange: payload, (err, result) ->
        expect(err).to.exist
        expect(fs.existsSync(m)).to.equal false
        done()
        return
      return

    it 'must not run backtick command substitution', (done) ->
      m = markerFor 'rr-backtick'
      gitLog gitDir: gitDir, revisionRange: "HEAD `touch #{m}`", (err, result) ->
        expect(err).to.exist
        expect(fs.existsSync(m)).to.equal false
        done()
        return
      return

    it 'must not allow command chaining via `;`', (done) ->
      m = markerFor 'rr-chain'
      gitLog gitDir: gitDir, revisionRange: "HEAD; touch #{m}; #", (err, result) ->
        expect(err).to.exist
        expect(fs.existsSync(m)).to.equal false
        done()
        return
      return

    it 'must reach git as a single argument, not as shell syntax', (done) ->
      m = markerFor 'rr-argv'
      payload = "HEAD; touch #{m}; #"
      gitLog gitDir: gitDir, revisionRange: payload, (err, result) ->
        expect(err.stderr).to.contain payload
        done()
        return
      return

    it 'must reject a revisionRange that looks like a git option', ->
      m = markerFor 'rr-option'
      f = ->
        gitLog gitDir: gitDir, revisionRange: '--output=' + m, ->
          return
      expect(f).to.throw TypeError
      expect(fs.existsSync(m)).to.equal false

  describe 'path', ->
    it 'must not allow command chaining via `;`', (done) ->
      m = markerFor 'path-chain'
      gitLog gitDir: gitDir, path: "readme; touch #{m}; #", (err, result) ->
        expect(err).to.not.exist
        expect(result).to.equal ''
        expect(fs.existsSync(m)).to.equal false
        done()
        return
      return

    it 'must not run $(...) command substitution', (done) ->
      m = markerFor 'path-subst'
      gitLog gitDir: gitDir, path: "readme $(touch #{m})", (err, result) ->
        expect(err).to.not.exist
        expect(result).to.equal ''
        expect(fs.existsSync(m)).to.equal false
        done()
        return
      return

    it 'must reach git as one pathspec, not as shell syntax', (done) ->
      m = markerFor 'path-argv'
      gitLog gitDir: gitDir, path: "readme && touch #{m}", (err, result) ->
        expect(err).to.not.exist
        expect(result).to.equal ''
        expect(fs.existsSync(m)).to.equal false
        done()
        return
      return

  describe 'gitDir', ->
    it 'must not allow single quote breakout', (done) ->
      m = markerFor 'gitdir-break'
      evil = pathLib.join os.tmpdir(), "git-commiters-gitdir-#{process.pid}-#{Date.now()}",
        "repo'; touch #{m}; echo 'x"
      copyDir gitDir, evil
      gitLog gitDir: evil, (err, result) ->
        fs.rmSync pathLib.dirname(evil), recursive: true, force: true
        expect(err).to.not.exist
        expect(fs.existsSync(m)).to.equal false
        expect(result).to.contain 'Riceball LEE snowyu.lee@gmail.com'
        done()
        return
      return

  describe 'exec options', ->
    it 'must not honour a caller supplied `shell` option', (done) ->
      m = markerFor 'opt-shell'
      opts = gitDir: gitDir, path: "readme && touch #{m}", shell: '/bin/sh'
      gitLog opts, (err, result) ->
        expect(result).to.equal ''
        expect(fs.existsSync(m)).to.equal false
        done()
        return
      return

    it 'still honours cwd given as a string', (done) ->
      dir = "git-commiters-cwd-#{process.pid}-#{Date.now()}"
      tmp = pathLib.join os.tmpdir(), dir
      copyDir gitDir, pathLib.join tmp, '.git'
      gitLog tmp, (err, result) ->
        fs.rmSync tmp, recursive: true, force: true
        expect(err).to.not.exist
        expect(result).to.contain 'Riceball LEE snowyu.lee@gmail.com'
        done()
        return
      return
