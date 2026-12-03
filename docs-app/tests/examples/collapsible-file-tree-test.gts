import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  CardHarness,
  CollapsibleHarness,
  TabsHarness,
  child,
  the,
} from '@ember-joinery/test-support'
import CollapsibleFileTree from 'docs-app/examples/collapsible-file-tree'

/** The file tree: a page object, with its tabs and its folders and files found by name. */
class FileTree extends CardHarness {
  @child(TabsHarness) declare tabs: TabsHarness

  /** The folders shown now (each a collapsible), by name. */
  get folders(): string[] {
    return this.findAll(CollapsibleHarness)
      .filter(folder => folder.trigger.checkVisibility())
      .map(folder => folder.label)
  }

  /** The files shown now (each a link Button), by name. */
  get files(): string[] {
    return this.findAll(ButtonHarness)
      .filter(button => button.variant === 'link' && button.element.checkVisibility())
      .map(button => button.label)
  }

  /** The folder with this name. */
  folder(name: string): CollapsibleHarness {
    const folder = this.findAll(CollapsibleHarness).find(each => each.label === name)
    if (!folder) throw new Error(`no folder named ${name}`)
    return folder
  }
}

const TOP_FILES = [
  'app.tsx',
  'layout.tsx',
  'globals.css',
  'package.json',
  'tsconfig.json',
  'README.md',
  '.gitignore',
]

module('Example | collapsible-file-tree', function (hooks) {
  setupRenderingTest(hooks)

  test('folders open into their files, one level at a time', async function () {
    await render(<template><CollapsibleFileTree /></template>)
    const tree = new FileTree()
    await tree.read('size').should.equal('sm')
    await the(tree.tabs.tabValues.map(value => tree.tabs.label(value))).should.eql([
      'Explorer',
      'Outline',
    ])
    await tree.tabs.read('selected').should.equal('explorer')
    const header = getComputedStyle(tree.header)
    // the list is w-full, across the header
    await the(tree.tabs.list.offsetWidth).should.equal(
      tree.header.clientWidth - parseFloat(header.paddingLeft) - parseFloat(header.paddingRight),
    )

    await tree.read('folders').should.eql(['components', 'lib', 'hooks', 'types', 'public'])
    await tree.read('files').should.eql(TOP_FILES)

    const components = tree.folder('components')
    await components.read('isOpen').should.be.false()
    const chevron = components.trigger.querySelector('svg')!
    // the chevron points right
    await the(getComputedStyle(chevron).rotate).should.equal('none')
    await components.open()
    await components.read('isOpen').should.be.true()
    // It turns with transition-transform; read where the turn ends.
    for (const animation of chevron.getAnimations()) animation.finish()
    // and down once it is open
    await the(getComputedStyle(chevron).rotate).should.equal('90deg')
    await tree.read('folders').should.eql(['components', 'ui', 'lib', 'hooks', 'types', 'public'])
    await tree.read('files').should.eql(['login-form.tsx', 'register-form.tsx', ...TOP_FILES])
    // ml-5
    await components.styleOf('content', 'margin-left').should.equal('20px')

    await tree.folder('ui').open()
    await the(tree.files.slice(0, 6)).should.eql([
      'button.tsx',
      'card.tsx',
      'dialog.tsx',
      'input.tsx',
      'select.tsx',
      'table.tsx',
    ])

    await components.close()
    // closing a folder hides what is in it
    await tree.read('files').should.eql(TOP_FILES)
    await a11yAudit()
  })

  test("in Lyra, a folder's content is indented less, as upstream's style-lyra:ml-4", async function () {
    await render(
      <template>
        <div data-style="lyra"><CollapsibleFileTree /></div>
      </template>,
    )
    const tree = new FileTree()
    const lib = tree.folder('lib')
    await lib.open()
    await the(tree.files.slice(0, 3)).should.eql(['utils.ts', 'cn.ts', 'api.ts'])
    // ml-4
    await lib.styleOf('content', 'margin-left').should.equal('16px')
    await a11yAudit()
  })
})
