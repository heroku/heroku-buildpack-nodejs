![nodejs](https://raw.githubusercontent.com/heroku/buildpacks/refs/heads/main/assets/images/buildpack-banner-node-js.png)

# Heroku Buildpack: Node.js

[![CI](https://github.com/heroku/heroku-buildpack-nodejs/actions/workflows/ci.yml/badge.svg)](https://github.com/heroku/heroku-buildpack-nodejs/actions/workflows/ci.yml)

This is the official [Heroku buildpack](https://devcenter.heroku.com/articles/buildpacks) for Node.js apps.

> This is the Heroku Classic Buildpack for Node.js. If you are instead looking for the Heroku Cloud Native Buildpack for Node.js, you may find it [here](https://github.com/heroku/buildpacks-nodejs).

## Getting Started

See the [Getting Started with Node.js on Heroku](https://devcenter.heroku.com/articles/getting-started-with-nodejs) tutorial.

## Application Requirements

A `package.json` file must be present in the root (top-level) directory of your app's source code.

The buildpack supports the npm, Yarn, and pnpm package managers, selected by the lockfile present in your app:
- `package-lock.json` (npm)
- `yarn.lock` (Yarn)
- `pnpm-lock.yaml` (pnpm)

If no lockfile is found, npm is used. A lockfile is strongly recommended for reproducible builds.

## Configuration

### Node.js Version

Specify the Node.js version for your app with the `engines.node` field in `package.json`:

```json
{
  "engines": {
    "node": "26.x"
  }
}
```

We recommend using a major version range (like `26.x`) rather than pinning an exact version, so your app automatically receives Node.js security and bug-fix updates.

If you don't specify a version, the buildpack uses the current recommended LTS release.

For the list of supported Node.js versions and package managers, see [Heroku Node.js Support Reference](https://devcenter.heroku.com/articles/nodejs-support).

### Build Configuration

For details on how the buildpack builds your app and the configuration options available, see:
- [Node.js Behavior in Heroku](https://devcenter.heroku.com/articles/nodejs-behavior-in-heroku)
- [Node.js Classic Buildpack Builds](https://devcenter.heroku.com/articles/nodejs-classic-buildpack-builds)

## Documentation

For more information about using Node.js on Heroku, see [Dev Center](https://devcenter.heroku.com/categories/nodejs-support).

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md) for how to set up, test and make changes to this repository.
