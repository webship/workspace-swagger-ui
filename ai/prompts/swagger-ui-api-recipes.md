Write scenarios for an API docs page from what it really shows: Authorize, Try it out and the shown response, with the API docs step pack.

The launch command below is for Claude Code, the default; the text between the triple quotes can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Write the scenarios of the <authorize|try it out|servers|schemas> part of the API docs page of the site <name> and run them
# ~/workspace/<dev|test|sandboxes|demos> · https://<name>.ddev.site<path of the docs page> · container-based (DDEV by default)
# credentials by handle of the users registry only; a suite never creates or deletes an account; no platform name in a step phrase
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-tools-swagger-ui.sh <name> --operations
   the operations, and which need authorization
2. In the browser: open the docs page, expand the operation, Try it out, Execute, open Authorize: note the scheme names, the parameter names, the codes
3. bash cmd-tools-testing.sh <name>
   the API docs step pack, if it is not there yet
4. Write tests/features/<authorize|try-it-out|servers|schemas>.feature with the phrases of the pack's README
5. bash cmd-tools-testing.sh <name> --dry-run --path tests/features/<file>.feature
6. bash cmd-tools-testing.sh <name> --run --path tests/features/<file>.feature

If a step does not match, find the real phrase; never invent one. If a run fails, read its message and hint before changing anything.
When the feature is green: how many scenarios and steps passed, and what the page showed that a person would miss.
"""
```
