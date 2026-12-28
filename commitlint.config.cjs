// Keep the original commit-kit header syntax and automatic commit exceptions.
const version = /^v?(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)(?:-[\da-z-]+(?:\.[\da-z-]+)*)?(?:\+[\da-z-]+(?:\.[\da-z-]+)*)?\b$/

module.exports = {
  extends: ['@commitlint/config-conventional'],
  defaultIgnores: false,
  ignores: [message => {
    const header = message.split('\n').find(line => !line.startsWith('#')) || ''
    return /^(Merge |WIP)/.test(header) || version.test(header)
  }],
  parserPreset: {
    parserOpts: {
      headerPattern: /^(?:fixup! |squash! )?(\w+)(?:\(([^)\s]+)\))?: (.+)$/,
      headerCorrespondence: ['type', 'scope', 'subject']
    }
  },
  plugins: [{
    rules: {
      'title-length': ({ header }, when, max) => [
        /^(fixup! |squash! )/.test(header) || header.length <= max,
        `header must not be longer than ${max} characters`
      ]
    }
  }],
  rules: {
    'type-enum': [2, 'always', ['feat', 'fix', 'docs', 'style', 'refactor', 'perf', 'test', 'build', 'ci', 'chore', 'revert']],
    'title-length': [2, 'always', 100],
    'header-max-length': [0],
    'header-trim': [0],
    'subject-case': [0],
    'subject-full-stop': [0],
    'body-leading-blank': [0],
    'body-max-line-length': [0],
    'footer-leading-blank': [0],
    'footer-max-line-length': [0]
  }
}
