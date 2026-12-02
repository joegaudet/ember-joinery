import compatModules from '@embroider/virtual/compat-modules'
import { startJig } from '@jig-ts/ember'
import App from 'test-app/app'
import config from 'test-app/config/environment'

void startJig({
  App,
  config,
  modules: compatModules,
  title: 'Joinery',
  stories: import.meta.glob('../app/stories/**/*.story.gts', { eager: true }),
  docs: import.meta.glob('../app/stories/**/*.docs.md', { eager: true }),
  start: 'Joinery/Introduction',
})
