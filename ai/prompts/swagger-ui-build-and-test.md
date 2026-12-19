Build an API docs demo project with its accounts in a sites folder and prove the API docs steps with its first webship-js feature.

The launch command below is for Claude Code, the default; the text between the triple quotes can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Build the API docs demo project named <name> with its accounts in this sites folder and test its docs page with webship-js
# ~/workspace/<dev|test|sandboxes|demos> · https://<name>.ddev.site · container-based (DDEV by default)
# the builder deletes a project of the same name first: stop if <name> is a project somebody still needs
# a generic project with no database (the web container capped at 512 MB): check free -g and df -h / first
# nothing on the host: the demo runs in the project's web container; made-up data, keys and tokens only
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-swagger-ui-project.sh <name> --install --add-users
   (the API docs demo of the step pack, the accounts administrator, editor and viewer)
2. bash cmd-tools-swagger-ui.sh <name>
   tell me the release of the docs page and its address
3. bash cmd-tools-swagger-ui.sh <name> --operations
4. bash cmd-tools-testing.sh <name>
   webship-js, the API docs step pack, the users registry and tests/features/api-docs.feature
5. bash cmd-tools-testing.sh <name> --dry-run --path tests/features/api-docs.feature
6. bash cmd-tools-testing.sh <name> --run --path tests/features/api-docs.feature

If a command fails, show the line that failed and stop. Do not retry with other flags.
When the feature is green: the address, the release of the docs page, how many scenarios and steps passed.
Then ask me whether to keep the project or remove it with: bash cmd-tools-remove.sh <name>
"""
```
