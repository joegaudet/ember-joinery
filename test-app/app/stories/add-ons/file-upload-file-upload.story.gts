import { Field, FieldDescription, FieldLabel } from '@ember-joinery/ember'
import { FileUpload } from '@ember-joinery/file-upload'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

/** A stand-in for a file the user picked earlier. */
const sample = (name: string, bytes: number, type: string) =>
  new File([new Uint8Array(bytes)], name, { type })

/** A stand-in for a picture: an SVG, so its preview has something to show. */
const picture = new File(
  [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40"><rect width="40" height="40" fill="#6366f1"/></svg>',
  ],
  'analytical-engine.svg',
  { type: 'image/svg+xml' },
)

const files = [picture, sample('note-g.pdf', 96_400, 'application/pdf')]

/** An empty control means the component's own default. */
const given = (value: string) => value || undefined

export const story = {
  name: 'Joinery Add-ons/File Upload/File Upload',
  props: createStoryProps({
    multiple: { type: 'boolean', label: 'Multiple', defaultValue: true },
    accept: { type: 'string', label: 'Accept', defaultValue: 'image/*,.pdf' },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
    invalid: { type: 'boolean', label: 'Invalid', defaultValue: false },
    prompt: {
      type: 'string',
      label: 'Prompt',
      defaultValue: '',
      description: 'Empty: the default.',
    },
    hint: { type: 'string', label: 'Hint', defaultValue: '', description: 'Empty: the default.' },
    description: {
      type: 'string',
      label: 'Description',
      defaultValue: 'Images or PDFs, up to 5 MB',
    },
  }),
  actions: createStoryActions({
    onValueChange: (value: File[]) => `files: ${value.map(file => file.name).join(', ') || 'none'}`,
  }),
}

export const template = <template>
  <Field style="max-width: 28rem;">
    <FieldLabel for="story-file-upload">Work samples</FieldLabel>
    <FileUpload
      @id="story-file-upload"
      @name="samples"
      @multiple={{story.props.multiple}}
      @accept={{story.props.accept}}
      @disabled={{story.props.disabled}}
      @required={{story.props.required}}
      @invalid={{story.props.invalid}}
      @prompt={{given story.props.prompt}}
      @hint={{given story.props.hint}}
      @description={{given story.props.description}}
      @defaultValue={{files}}
      @onValueChange={{story.actions.onValueChange}}
      @describedBy="story-file-upload-help"
    />
    <FieldDescription id="story-file-upload-help">Add the files that show your work.</FieldDescription>
  </Field>
</template>
