# Welcome to Express

> Express is a small, fast web framework for Node.js. Developers use it to build web servers and APIs: you tell it "when someone visits `/hello`, run this function", and it handles the HTTP details.
> Generated 2026-12-15 from commit `43fca52` (version 5.3.0) by the `repo-onboarding` skill. Some details may drift, so trust the code.

---

## 1. TL;DR (read this first)

- **What it is:** the `express` npm package, a library other people install, not an app you deploy (`package.json:3`).
- **Tech stack:** plain JavaScript (CommonJS, no TypeScript, no build step), Node.js 18+ (`package.json:83`), tested with Mocha + Supertest.
- **Run it:** `npm install` then `node examples/hello-world`, and open http://localhost:3000 (`Readme.md`, "Examples").
- **Test it:** `npm test` (`package.json:94`).
- **Where to start reading:** `lib/express.js` (81 lines), then `lib/application.js`, then one test such as `test/res.status.js`.

## 2. The big picture

A web server receives **requests** (someone asks for a URL) and sends back **responses** (a page, JSON, a file). Node.js can already do this, but the raw API is low-level. Express adds three things on top:

1. **Routing:** match a method and URL (`GET /users/42`) to your function.
2. **Middleware:** a chain of small functions that each get to look at or change the request before it reaches your route (logging, parsing JSON, checking login).
3. **Helpers:** friendly methods like `res.json()`, `res.redirect()` and `req.ip`.

The code in this repo is small (about 2,800 lines in `lib/`). Much of the work is delegated to small single-purpose npm packages: routing itself lives in the separate `router` package, body parsing in `body-parser`, static files in `serve-static`, and so on (`package.json:34-62`). Express's job is to glue them into one pleasant API.

```mermaid
flowchart LR
  Client[Browser / API client] -->|HTTP request| Node[Node http server]
  Node -->|"app(req, res)"| App["app.handle()<br/>lib/application.js"]
  App -->|adds req/res helpers| Router["router package<br/>(separate repo)"]
  Router --> MW[Middleware chain<br/>e.g. express.json]
  MW --> Route[Your route handler]
  Route -->|"res.send / res.json"| Res["lib/response.js"]
  Res -->|HTTP response| Client
  Router -->|error or no match| Final["finalhandler package<br/>404 / 500 page"]
```

## 3. Repository map

| Path | What lives here | When you'd touch it |
|------|-----------------|---------------------|
| `index.js` | One line: re-exports `lib/express.js` | Almost never |
| `lib/express.js` | `createApplication()`, the thing you call as `express()`; also exposes `express.json`, `express.static`, `Router` | Changing what the package exports |
| `lib/application.js` | The `app` object: settings, `use`, `get/post/...`, `route`, `render`, `listen` | App-level behavior and settings |
| `lib/request.js` | Extra properties on `req`: `req.ip`, `req.query`, `req.hostname`, `req.accepts()`... | Fixing or adding request helpers |
| `lib/response.js` | Extra methods on `res`: `send`, `json`, `redirect`, `cookie`, `sendFile`, `render`... (largest file, 1,050 lines) | Fixing or adding response helpers |
| `lib/view.js` | Finds and renders template files (`res.render`) | Template engine behavior |
| `lib/utils.js` | Internal helpers: ETag creation, query-parser and trust-proxy setup | Rarely, usually alongside a feature |
| `test/` | One file per public API, named after it (`res.json.js`, `req.ip.js`, `app.use.js`) | Every code change |
| `test/acceptance/` | Tests that run the apps in `examples/` end to end | When you change an example |
| `test/support/env.js` | Sets `NODE_ENV=test` and silences deprecation warnings during tests | Rarely |
| `examples/` | 26 small runnable apps, listed in `examples/README.md` | Learning, or improving docs-by-example |
| `.github/workflows/` | CI: lint, tests on many Node versions, CodeQL security scan, npm publish | Changing checks or release automation |
| `History.md` | Changelog | Maintainers update it on release |
| `.eslintrc.yml`, `.editorconfig` | Code style rules | When lint complains |

## 4. Run it locally

**Prerequisites**
- Node.js **18 or newer** (`package.json:83`). CI tests versions 18 through 26 (`.github/workflows/ci.yml:49`).
- npm, which comes with Node.
- Git.

There's nothing to configure: no database, no `.env` file and no secrets.

```bash
git clone https://github.com/expressjs/express.git
cd express
npm install                     # Readme.md, "Running Tests"

npm test                        # all unit + acceptance tests (package.json:94)
npm run lint                    # ESLint (package.json:92)
npm run test-cov                # tests + HTML coverage report in ./coverage (package.json:96)

node examples/hello-world       # Readme.md, "Examples"; then visit http://localhost:3000
```

**Environment variables (names only)**
| Name | Purpose | Read in |
|------|---------|---------|
| `NODE_ENV` | `production` turns on view caching and hides error details; defaults to `development` | `lib/application.js:91`, `:138` |
| `NO_DEPRECATION` | Silences deprecation warnings (set automatically in tests) | `test/support/env.js` |
| `DEBUG` | `DEBUG=express:*` prints internal logs via the `debug` package (unverified: standard `debug` package behavior; Express logs with it in `lib/application.js:107`) | `debug` package |

**Common setup problems**
- `examples/search` and `examples/online` need a running **Redis** server and an extra `npm install redis` (see comments at the top of `examples/search/index.js:3-8`). Skip them unless you have Redis.
- Port 3000 already in use: stop the other process. Each example hard-codes port 3000 (e.g. `examples/hello-world/index.js:13`).

## 5. How it works: one request, end to end

Follow `GET /` through the hello-world example (`examples/hello-world/index.js`):

```js
const app = express()
app.get('/', (req, res) => res.send('Hello World'))
app.listen(3000)
```

**At startup**
1. `lib/express.js:36` (`createApplication()`). The surprising part: **`app` is a plain function** `(req, res, next) => app.handle(...)` (line 37). That's why the same object can be passed to Node's `http.createServer` or mounted inside another Express app.
2. `lib/express.js:41-42`. The app's methods (`get`, `use`, `listen`...) are copied onto that function from `lib/application.js` ("mixin").
3. `lib/application.js:90` (`defaultConfiguration()`). Sets defaults: `etag: weak`, `x-powered-by` on, `trust proxy` off, and reads `NODE_ENV`.
4. `lib/application.js:471-481`. `app.get('/', fn)` is generated for every HTTP method. It calls `this.route(path)` (line 478), which hands off to the router package (`lib/application.js:257`). Note that `app.get('name')` with one argument reads a *setting* instead (line 473).
5. `lib/application.js:598` (`app.listen()`) is just `http.createServer(this)` plus `server.listen(...)` (line 599).

**When a request arrives**

6. Node calls `app(req, res)`, which calls `app.handle()` at `lib/application.js:152`.
7. `lib/application.js:160-161` adds the `X-Powered-By: Express` header.
8. `lib/application.js:169-170` is the key trick. It **swaps the prototype** of Node's plain `req`/`res` objects so they inherit from `lib/request.js` and `lib/response.js`. That's how `res.send` and `req.ip` suddenly exist.
9. `lib/application.js:177`: `this.router.handle(req, res, done)`. The external `router` package walks the middleware and routes in order and finds our `GET /` handler.
10. Our handler calls `res.send('Hello World')`, which runs `lib/response.js:126`. It:
    - sets `Content-Type` to HTML with utf-8,
    - sets `Content-Length`,
    - generates an **ETag** (`lib/response.js:190`),
    - returns `304 Not Modified` with no body if the browser's cached copy is still **fresh** (`lib/response.js:196`),
    - skips the body for `HEAD` requests (`lib/response.js:213`),
    - otherwise calls Node's `res.end()`.
11. If nothing matched or something threw, the router calls `done`. That's the `finalhandler` package (`lib/application.js:154`), which sends a 404 or 500 page.

## 6. Key concepts and glossary

| Term | Meaning in this project | Where you'll see it |
|------|-------------------------|---------------------|
| **Middleware** | A function `(req, res, next)` that runs before your route. It can modify `req`/`res`, end the response, or call `next()` to continue | `app.use()` at `lib/application.js:190` |
| **Error middleware** | Middleware with **four** arguments `(err, req, res, next)`; only runs when an error occurred | `examples/error/index.js` |
| **Route / Router** | A path + method → handler mapping. `express.Router()` makes a mini-app of routes you can mount | `lib/express.js:70-71` (re-exported from `router` package) |
| **Mounting** | Using one app or router inside another at a path, e.g. `app.use('/admin', adminApp)`. The child app gets a `mount` event | `lib/application.js:230-240`, `:109` |
| **Settings** | App config read and written with `app.set` / `app.get(name)` / `app.enable` | `lib/application.js:351-463` |
| **Prototype** | JavaScript's inheritance mechanism; Express attaches helpers by changing `req`/`res` prototypes | `lib/application.js:169` |
| **Mixin** | Copying methods from one object onto another | `lib/express.js:41` |
| **ETag** | A fingerprint of the response body, letting browsers ask "has this changed?" | `lib/utils.js:40-51` |
| **Fresh / stale** | Whether the client's cached copy is still valid (fresh → send 304) | `lib/request.js:469`, `:497` |
| **Content negotiation** | Choosing a response format (HTML/JSON/…) based on the client's `Accept` header | `req.accepts` `lib/request.js:127`, `res.format` `lib/response.js:574` |
| **Trust proxy** | Whether to believe `X-Forwarded-*` headers from a load balancer when computing `req.ip`, `req.protocol` | `lib/utils.js:194`, `lib/request.js:297-357` |
| **View / template engine** | Turning a template file (EJS, Handlebars...) into HTML via `res.render` | `lib/view.js`, `examples/ejs` |
| **Locals** | Variables available to templates: `app.locals` (whole app) and `res.locals` (one request) | `lib/application.js:125`, `:173` |
| **Supertest** | Test library that fires fake HTTP requests at an app without opening a real port | every file in `test/` |

## 7. How we work here

- **Code style:** ESLint (`.eslintrc.yml`). 2-space indent, `===` (except `== null`), no trailing spaces, file must end with a newline, and **don't use the global `Buffer`**: import it from `node:buffer`. Run `npm run lint:fix` before committing.
- **Language level:** ES2022 syntax is allowed (`.eslintrc.yml`), but older code uses `var` and `function`. Match the style of the file you're editing.
- **Tests:** Mocha + Supertest. **One test file per API**, named exactly after it (`res.cookie` → `test/res.cookie.js`). Pattern: create an app, add a tiny handler, fire a request, assert on the response (see `test/res.status.js`). Run one file with `npx mocha --require test/support/env test/res.status.js` (unverified: derived from the `test` script in `package.json:94`). Mocha's `--check-leaks` flag fails tests that create accidental globals.
- **Coverage:** the project advertises "super-high test coverage" (`Readme.md`). A code change without a test will likely be asked for one.
- **CI checks on every PR** (`.github/workflows/ci.yml`): lint, tests on Node 18–26 across operating systems, and a coverage upload. There are also a CodeQL security scan and an OpenSSF Scorecard (`codeql.yml`, `scorecard.yml`).
- **Branches:** CI runs for `master`, `4.x`, `5.x`, `5.0` (`ci.yml:8-10`). Express 4 is still maintained on its own branch (`legacy.yml`).
- **Contributing rules and Code of Conduct** live in the org-wide `expressjs/.github` repo, not this one (`Readme.md:281-282`).
- **Security bugs:** never open a public issue; follow the security policy linked in `Readme.md`, "Security Issues".
- **Releases:** published to npm by `.github/workflows/npm-publish.yml`. Changes are recorded in `History.md`.

## 8. Gotchas and sharp edges

- **Routing isn't in this repo.** `app.get` / `app.use` / `Router` delegate to the separate [`router`](https://github.com/pillarjs/router) package. Path-matching bugs usually belong there.
- **Lots of behavior lives in dependencies:** `body-parser` (`express.json`), `serve-static` (`express.static`), `finalhandler` (default 404/500), `send` (`res.sendFile`). Check `package.json:34-62` before assuming code is local.
- **`app.get` does two things:** with 1 argument it reads a setting, with 2+ it defines a route (`lib/application.js:473`).
- **`req`/`res` aren't new objects.** They are Node's own objects with swapped prototypes. Adding a property to `lib/response.js` adds it to every response.
- **Sub-apps inherit settings** from their parent when mounted (`lib/application.js:118-121`), which can surprise you in tests.
- **This is a widely used public library:** any behavior change can break millions of apps. Changes are often labelled breaking and held for a major version.
- **Redis-dependent examples** (`search`, `online`) won't run without Redis.
- No TODO/FIXME comments were found in `lib/` or `test/`, so known problems are tracked in GitHub issues, not in the code.

## 9. Your first week

**Suggested reading path**
1. `examples/hello-world/index.js`: the smallest working app.
2. `lib/express.js`: how `express()` builds an app (about 45 lines of real code).
3. `lib/application.js:59-178`: `init`, `defaultConfiguration`, `handle`: the request lifecycle.
4. `lib/response.js:126-215`: `res.send`, the most-used method, with ETag and caching logic.
5. `test/res.send.js`: see how behavior is pinned down by tests.
6. `lib/request.js:230-260` and `:340-380`: `req.query` and `req.ip`, to see the getter pattern and trust proxy.
7. `examples/error/index.js` and `examples/route-separation/`: real-world patterns.
8. Skim the `router` package's README to understand what's delegated.

**Good first tasks**
- No open issues labelled `good first issue` were found via GitHub search on the scan date. Check the issue tracker again, since labels change.
- **Add acceptance tests for untested examples.** These examples have no matching file in `test/acceptance/`: `route-middleware`, `static-files`, `view-constructor`, `view-locals` (plus `online`, `search` and `session`, which need Redis). Copy the pattern from `test/acceptance/hello-world.js`.
- **Improve example docs:** add a one-line "how to run" comment to examples that lack one.
- **Read a recent merged PR** that touched `lib/response.js` to learn the review expectations.

## 10. Check your understanding

1. What type of JavaScript value does `express()` return, and why does that matter?
2. Where do `res.json` and `req.ip` come from, and how do they get attached to Node's objects?
3. You found a bug in how `/users/:id` paths are matched. Which repository should the fix go in?
4. What's the difference between `app.get('env')` and `app.get('/env', handler)`?
5. How do you run the test suite, and what library sends the fake HTTP requests?

<details><summary>Answers</summary>

1. A **function** `(req, res, next)` (`lib/express.js:37`). It can be handed straight to `http.createServer`, or mounted inside another app.
2. From `lib/response.js` and `lib/request.js`. `app.handle` swaps each request's prototypes to them (`lib/application.js:169-170`).
3. The separate **`router`** package (pillarjs/router), not this repo.
4. One argument reads a **setting**; two or more define a **GET route** (`lib/application.js:473-479`).
5. `npm install && npm test`; **Supertest** sends the requests, and Mocha runs them.

</details>

## 11. Where to get help

- Official docs and guides: https://expressjs.com/
- Contributing guide and Code of Conduct: the `expressjs/.github` repository (links in `Readme.md:281-282`)
- Issue tracker: https://github.com/expressjs/express/issues
- Maintainer roster (Technical Committee and triagers): `Readme.md`, "Current project team members"
- Security reports: the security policy linked in `Readme.md`, "Security Issues"
