chai            = require 'chai'
should          = chai.should()
expect          = chai.expect

isRepositoryExists  = require '../src/is-repository-exists'

gitDir            = __dirname + '/fixtures/git.git'

describe 'is-repository-exists', ->
  it 'returns the given git dir when it exists', ->
    expect(isRepositoryExists gitDir: gitDir).to.equal gitDir

  it 'throws a TypeError naming the missing path', ->
    err = null
    try
      isRepositoryExists gitDir: 'no-such-dir'
    catch e
      err = e
    expect(err).to.be.instanceof TypeError
    expect(err.message).to.contain 'invalid .git repository'
    expect(err.message).to.contain 'no-such-dir'

  it 'does not throw when no options given', ->
    expect(isRepositoryExists()).to.not.exist
