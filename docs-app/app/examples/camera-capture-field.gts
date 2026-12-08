import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { CameraCapture } from '@ember-joinery/ember'

export default class CameraCaptureField extends Component {
  @tracked photos = 0
  @tracked files = 0
  @tracked notes = 0

  savePhoto = (): void => {
    this.photos++
  }

  saveFiles = (files: File[]): void => {
    this.files += files.length
  }

  saveNote = (): void => {
    this.notes++
  }

  <template>
    <div class="flex w-full max-w-md flex-col gap-2">
      <CameraCapture
        @facingMode="environment"
        @continuous={{true}}
        @audio={{true}}
        @onCapture={{this.savePhoto}}
        @onFiles={{this.saveFiles}}
        @onVoice={{this.saveNote}}
      />
      <p class="text-sm" data-test-saved>Photos:
        {{this.photos}}. Files:
        {{this.files}}. Voice notes:
        {{this.notes}}.</p>
    </div>
  </template>
}
