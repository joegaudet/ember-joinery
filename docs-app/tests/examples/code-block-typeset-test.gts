import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockTypeset from 'docs-app/examples/code-block-typeset'

/** The code block, with the article around it and its neighbours. */
class ArticleCodeBlock extends CodeBlockHarness {
  get article(): HTMLElement {
    return this.element.parentElement!
  }

  get heading(): HTMLElement | null {
    return this.article.querySelector('h3')
  }

  get before(): Element | null {
    return this.element.previousElementSibling
  }

  get after(): Element | null {
    return this.element.nextElementSibling
  }
}

module('Example | code-block-typeset', function (hooks) {
  setupRenderingTest(hooks)

  test('a block between the paragraphs of an article', async function () {
    await render(<template><CodeBlockTypeset /></template>)
    const block = new ArticleCodeBlock()
    await block.classesOf('article').should.include('typeset')
    await block.textOf('heading').should.equal('Stream a response')
    await block.tagNameOf('before').should.equal('p')
    await block.tagNameOf('after').should.equal('p')
    await block.read('title').should.equal('app/api/chat/route.ts')
    await block.read('isNumbered').should.be.true()
    await block.read('isHighlighted').should.be.true()
    await a11yAudit()
  })
})
