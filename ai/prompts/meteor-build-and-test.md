Build an app of the Meteor framework with the test app and its default accounts in a sites folder and prove it with its first webship-js feature.

The launch command below is for Claude Code, the default; the text between the triple quotes can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Build the Meteor app named <name> with the framework's release <3.6.4|X.Y.Z> with the test app and its default accounts in this sites folder and test it with webship-js
# ~/workspace/<dev|test|sandboxes|demos> · https://<name>.ddev.site · container-based (DDEV by default)
# the builder deletes a project of the same name first: stop if <name> is an app somebody still needs
# a project of type generic (the web container capped at 2 GB; the framework's tool takes 2.4 GB of disk in the project): check free -g and df -h / first, build one app at a time
# nothing on the host: the framework's tool, Node.js and MongoDB run in the container; only the open-source framework and its own packages, no account anywhere
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-meteor-project.sh <name> --meteor-version <3.6.4|X.Y.Z> --install --add-users
   (the skeleton of the framework's tool, the test app built for production, the accounts administrator, editor and viewer)
2. bash cmd-tools-meteor-cli.sh <name>
   tell me the release, the address, the build and what it holds
3. bash cmd-tools-testing.sh <name>
   webship-js, the step pack, the users registry and tests/features/site.feature
4. bash cmd-tools-testing.sh <name> --dry-run --path tests/features/site.feature
5. bash cmd-tools-testing.sh <name> --run --path tests/features/site.feature

If a command fails, show the line that failed and stop. Do not retry with other flags.
When the feature is green: the address, the release, how many scenarios and steps passed.
Then ask me whether to keep the app or remove it with: bash cmd-tools-remove.sh <name>
"""
```
