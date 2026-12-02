import { Field, FieldDescription, FieldLabel } from '@ember-joinery/ember'
import { RichTextEditor, type RichTextTool, type RichTextValue } from '@ember-joinery/tiptap'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const body =
  '<h2>What is new</h2>' +
  '<p>Four new controls, each in its <strong>own package</strong>, so you install only ' +
  'what you <em>use</em>:</p>' +
  '<ul><li><p>Date pickers</p></li><li><p>Phone numbers</p></li>' +
  '<li><p>File uploads</p></li><li><p>Rich text</p></li></ul>'

const toolbars: Record<string, readonly RichTextTool[] | false | undefined> = {
  full: undefined,
  marks: ['bold', 'italic', 'underline', 'strike', 'code'],
  none: false,
}

const toolbarFor = (name: string) => toolbars[name]

export const story = {
  name: 'Joinery Add-ons/Tiptap/Rich Text Editor',
  props: createStoryProps({
    toolbar: {
      type: 'select',
      label: 'Toolbar',
      defaultValue: 'full',
      options: ['full', 'marks', 'none'],
    },
    output: { type: 'select', label: 'Output', defaultValue: 'html', options: ['html', 'json'] },
    placeholder: { type: 'string', label: 'Placeholder', defaultValue: 'Write something' },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    readonly: { type: 'boolean', label: 'Read only', defaultValue: false },
    invalid: { type: 'boolean', label: 'Invalid', defaultValue: false },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
  }),
  actions: createStoryActions({
    onValueChange: (value: RichTextValue) =>
      `value: ${(typeof value === 'string' ? value : JSON.stringify(value)).slice(0, 80)}`,
  }),
}

export const template = <template>
  <Field style="max-width: 40rem;">
    <FieldLabel for="story-rich-text">Body</FieldLabel>
    <RichTextEditor
      @name="body"
      @id="story-rich-text"
      @defaultValue={{body}}
      @onValueChange={{story.actions.onValueChange}}
      @toolbar={{toolbarFor story.props.toolbar}}
      @output={{story.props.output}}
      @placeholder={{story.props.placeholder}}
      @disabled={{story.props.disabled}}
      @readonly={{story.props.readonly}}
      @invalid={{story.props.invalid}}
      @required={{story.props.required}}
      @describedBy="story-rich-text-hint"
    />
    <FieldDescription id="story-rich-text-hint">
      Markdown shortcuts work too: ## for a heading, - for a list
    </FieldDescription>
  </Field>
</template>
