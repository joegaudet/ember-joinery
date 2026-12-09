# System Rail

Whether the screen has a system rail. The iPhone Duo outer screen has one: its system controls
are in a rail at the right, and Safari lets the page draw under it. The
[shell toolbar](/components/app-shell.md#toolbar) uses it. Joinery's own.

<Example @name="system-rail-status" @title="Does this screen have a rail?" />

## Usage

```gts
import Component from '@glimmer/component'
import { systemRail } from '@ember-joinery/primitives/system-rail'

export default class Status extends Component {
  rail = systemRail(this)

  <template>{{if this.rail.matches "Rail" "No rail"}}</template>
}
```

`systemRail(parent)` follows the screen until `parent` is destroyed. Reading `matches` is
reactive, so the template changes when the user turns the phone.

WebKit gives no device check and no `env()` value for the rail. So the check is the size of the
screen, `SYSTEM_RAIL_QUERY`: portrait, 440 to 520px wide, and at most 720px high. No other phone
is this wide and this short in portrait. In landscape, `matches` is `false`.

## API

| Export                      | What it is                                                                                                          |
| --------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| `systemRail(parent, view?)` | `{ matches }`, followed until `parent` is destroyed. `view` is the window to ask; without one, `matches` is `false` |
| `SYSTEM_RAIL_QUERY`         | The media query                                                                                                     |
