# Open Accessible for Discourse

Adds the Open Accessible launcher to every Discourse page. One plugin covers the English, Spanish, French, German, and Korean widget builds.

## Install

Copy this folder into your Discourse `plugins` directory so the path is:

`plugins/discourse-open-accessible/plugin.rb`

Rebuild or restart Discourse. In the admin settings, open Plugins and find Open Accessible.

## Settings

- **Site key** — optional key from [Open Accessible](https://openaccessible.com). It selects which tools are on. Leave it blank to show the full set. The key stays on the server.
- **Language** — `auto` follows each member’s Discourse language. `en`, `es`, `fr`, `de`, and `ko` load `widget.js`, `es-widget.js`, `fr-widget.js`, `de-widget.js`, and `ko-widget.js`.
- **Position and color** — launcher corner and accent. These override the same options on the Open Accessible site key.
- **API base** — where this server sends site, translate, and dictionary requests. The default is `https://api.openaccessible.com`. Browsers talk only to this forum at `/open-accessible`, and Discourse forwards the request.

The widget scripts served to the forum are the copies in `public/`. They match the builds at the root of this repository. After editing those builds, copy them into `public/` again.

## What members get

Text size, readable font, spacing, contrast, link emphasis, motion controls, reading guide and mask, text to speech, page translation, dictionary lookup, and the quick profiles. Choices are stored in the browser and kept as members move between topics.
