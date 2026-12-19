---
name: swagger-ui-scenarios
description: Write webship-js scenarios for an API docs page (the one most OpenAPI services serve) from phrases that exist — the API docs step pack's steps by area (the page and its APIs, servers, tags, filter and deep links, Authorize and Logout, Try it out with parameters and a request body, Execute and the shown response, schemas), the handles of the users registry, the traps found on the real page, and three features that pass on an API docs demo built with its accounts. Use when writing or fixing a scenario of an API docs page, checking what Try it out sends, or turning a manual look at the docs into a feature.
---

# swagger-ui-scenarios

Scenarios for an API docs page, in a container-based workspace (DDEV by default), with webship-js and
`@webship-js/swagger-ui-steps` once `bash cmd-tools-testing.sh <site>` set the project up. Every phrase below exists in
the pack or in webship-js; a scenario names no platform. A demo to practise on: `bash cmd-swagger-ui-project.sh <name>
--install --add-users`.

## The page and its APIs

```gherkin
Given I am on the API docs
Given I am on the API docs at "/explore"
Then the API title should be "Library API"
And the API version should be "1.4.0"
And the API description format should be "OAS 3.1"
When I choose the API definition "Notes API"
Then the API definition "Notes API" should be chosen
When I load the API description from "/openapi/notes.json"
Then the API docs should be loaded
Then the API docs should show the error "Failed to load API definition"
```

## Servers

```gherkin
When I choose the server "/api/v2"
Then the chosen server should be "/api/v2"
When I set the server variable "version" to "v2"
Then the computed server address should be "/notes-api/v2"
```

## Tags, operations, filter and deep links

An operation is named as a person reads it: `"GET /books"`, its summary (`"List the books"`), or its deep link
(`"books/listBooks"`).

```gherkin
Then the tag "books" should be listed
When I collapse the tag "books"
Then the tag "books" should be collapsed
When I filter the operations by "authors"
Then the API docs should list 2 operations
Then the operation "GET /books" should be listed
And the operation "GET /books-by-year" should be deprecated
And the operation "GET /books" should have the summary "List the books"
When I expand the operation "GET /books/{bookId}"
Then the operation "GET /books/{bookId}" should be expanded
And the deep link should be "#/books/getBook"
And the operation "GET /books/{bookId}" should document the response code 404
```

## Authorize

Credentials come from the users registry by handle; the scheme is named as the dialog names it.

```gherkin
When I authorize "ApiKeyAuth" as "editor"
When I authorize "BearerAuth" as "administrator"
When I authorize "BasicAuth" as "viewer"
When I authorize "ApiKeyAuth" with the value "not-a-key"
Then the scheme "ApiKeyAuth" should be authorized
And the Authorize button should show a closed lock
And the operation "POST /books" should show a closed lock
When I log out of "ApiKeyAuth"
Then the authorization dialog should offer "BearerAuth"
```

## Try it out and the shown response

```gherkin
When I try out the operation "GET /books"
And I set the parameter "genre" to "science"
And I execute the operation
Then the shown response code should be 200
And the shown request URL should contain "genre=science"
And the shown response value "0.title" should be "Maps of the Small Stars"
And the shown response body should contain "Counting Rivers"
And the shown response header "x-total-count" should contain "3"
And the shown curl command should contain "accept"
When I choose the request content type "application/x-www-form-urlencoded"
And I set the request body field "title" to "Night Trains"
When I attach the file "notes.txt" to the request body field "file"
Then the request should be refused with "Required field is not provided"
And the parameter "bookId" should be marked as invalid
```

A raw body is set with `When I set the request body to:` and a doc string.

## Schemas

```gherkin
Then the schema "Book" should be listed
When I expand the schema "NewBook"
Then the schema "NewBook" should have the required property "title"
And the schema "NewBook" should not have the property "id"
```

## Traps found on the real page

- The page checks a value against the description before it sends it: a required value missing or a number out of
  range is refused on the page, with no request (`the request should be refused with "..."`).
- A deep link is read when the page loads; the steps load the page again for a link that changes only after "#".
- Credentials are forgotten on reload unless the page keeps them.
- The browser logs an expected 4xx answer as "Failed to load resource": such a scenario carries `@js-off`.
- Over HTTP/2 a load error says "response status is 404", over HTTP/1.1 "Not Found": check the address instead.

## Examples

Three whole features that pass on a demo built with `--install --add-users`:

- `examples/docs-page.feature`: the APIs, the address box, servers and a server variable;
- `examples/authorize.feature`: an API key, a bearer token, basic auth, Logout and the refusals by role;
- `examples/try-it-out.feature`: parameters, a JSON body, a form body, a list parameter and a file.

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For an API docs page.** Start with `ch11-api-testing-recipes.md` (what the page sends and what the API answers),
  `ch10-authentication-authorization.md` (signing in with a key or a token, and the refusals) and
  `ch07-waiting-dynamic-content.md` (waiting on the page's own signals, never on the clock).
