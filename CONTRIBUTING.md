# Contributing to BloodUI

Thanks for looking at BloodUI. Issues and pull requests are welcome.

## Setup

Install Blood 0.0.26 and put `$HOME/.blood/bin` on your `PATH`. The package pins that compiler in `package.blood`. On Linux, the native UI dependency needs Clang and the Wayland, XCB, xkbcommon, FreeType, HarfBuzz, and Fontconfig development packages.

Read [AGENT_GUIDE.md](AGENT_GUIDE.md) before changing components, docs, or the install registry. It is the map of this repository.

## Checks

Before a pull request:

```sh
blood check
blood test
```

When you change `registry/`:

```sh
sh scripts/build-registry.sh
```

Commit the updated files under `public/r/`. The docs site serves those files at `/r/`.

When you change Blood sources that the browser demo must include, or the agent guide:

```sh
sh scripts/build-web.sh
```

That script refreshes `web/AGENT_GUIDE.md`, `web/agent-guide.md`, `public/r/`, and `web/app.wasm`. Commit `web/app.wasm` when the demo build changes. The checked-in binary is what `scripts/serve.sh` runs.

## Pull requests

- Describe the behavior you changed and how you checked it.
- Keep component modules free of demo-app state. Put example state in `src/demo/` or in the caller.
- Use `Theme` tokens for color. Keep examples runnable.
- Update the component docs, `registry/components/`, and `registry/demos/` when public usage or installable files change.
- Leave unrelated files alone.

## Releases

Blood has no central package registry. A release is a git tag on this repository, for example `v0.1.0`, matching `version` in `package.blood`. Add an entry to [CHANGELOG.md](CHANGELOG.md) for the tag.

The supported way to use a component in another app is to copy the files named by its registry JSON. The package also contains the preview program.

## Conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). Report security issues through [SECURITY.md](SECURITY.md).
