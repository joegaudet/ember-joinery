import { FileCode } from 'lucide'
import { Icon } from '@ember-joinery/ember'
import { CodeBlock, highlightedCode } from '@ember-joinery/code-block'
import { createStoryProps } from '@jig-ts/ember'

const sample = `import { streamText } from "ai"

export async function POST(request: Request) {
  const { messages } = await request.json()

  const result = streamText({
    model: "your-provider/your-model-id",
    system: "You are a helpful assistant. Answer in one short paragraph.",
    messages,
  })

  return result.toUIMessageStreamResponse()
}`

export const story = {
  name: 'Joinery Add-ons/Code Block/Code Block',
  props: createStoryProps({
    title: { type: 'string', label: 'Title', defaultValue: 'app/api/chat/route.ts' },
    code: { type: 'string', label: 'Code', defaultValue: sample, multiline: true },
    language: {
      type: 'select',
      label: 'Language',
      defaultValue: 'ts',
      options: ['ts', 'javascript', 'json', 'bash', 'css', 'html', 'markdown'],
    },
    variant: {
      type: 'select',
      label: 'Variant',
      defaultValue: 'default',
      options: ['default', 'destructive'],
    },
    size: { type: 'select', label: 'Size', defaultValue: 'default', options: ['default', 'sm'] },
    lineNumbers: { type: 'boolean', label: 'Line numbers', defaultValue: true },
    startLine: { type: 'number', label: 'Start line', defaultValue: 1, min: 1 },
    wrap: { type: 'boolean', label: 'Wrap lines', defaultValue: false },
  }),
}

export const template = <template>
  <div style="max-width: 36rem;">
    <CodeBlock @variant={{story.props.variant}} @size={{story.props.size}} as |b|>
      <b.Header>
        <b.Title><Icon @icon={{FileCode}} />{{story.props.title}}</b.Title>
        <b.Actions>
          <b.CopyButton @value={{story.props.code}} />
        </b.Actions>
      </b.Header>
      <b.Content
        @wrap={{story.props.wrap}}
        @lineNumbers={{story.props.lineNumbers}}
        @startLine={{story.props.startLine}}
      >
        {{#each (highlightedCode story.props.code story.props.language) as |line|}}
          <b.Line @code={{line}} />
        {{/each}}
      </b.Content>
    </CodeBlock>
  </div>
</template>
