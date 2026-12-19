/**
 * Meteor for Webship Workspace: a platform plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the CLI tool in the sites
 * folders, their functions and argparse under core/scripts/plugins/meteor/ (with the first feature of an app), and its
 * AI items (ai/ in this package) in the folder of their kind: the agents in AI Agents, the skill in AI Skills, the
 * command in AI Commands, the prompts in AI Prompts. The dashboard needs nothing drawn for it: the builder is in the
 * Build list because it is a cmd-*-project.sh, the row menus are the core's, the AI items are listed like any other.
 * What register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/**
 * The plugin's name. A Meteor app is a DDEV project of type generic: the plugin claims it with .ddev/config.meteor.yaml,
 * and the core's tools call its functions under meteor.
 */
export const PLATFORM = 'meteor';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-meteor-project.sh', 'cmd-tools-meteor-cli.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['meteor-site-builder', 'meteor-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['meteor-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['meteor-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['meteor-build-and-test', 'meteor-scenarios-for-an-area'];

/** What the assistant is told about Meteor in this workspace. */
export function assistantContext(): string {
  return [
    'Meteor (a plugin, @webship.co/workspace-meteor): an app is built with',
    '`bash cmd-meteor-project.sh <name> --install --add-users` from a sites folder (dev, test, sandboxes, demos):',
    'the framework\'s own tool (release 3.6.4 by default, with `--meteor-version`; downloaded into the project with its own Node.js and MongoDB server)',
    'makes the skeleton with the framework\'s own templates in a DDEV project of type generic (the web container capped at 2 GB) at https://<name>.ddev.site.',
    '`--install` adds the test app of the step pack @webship-js/meteor-steps (the standard login buttons, roles, a shared task list with its server methods,',
    'the mail of the accounts to the project\'s Mailpit, one server method that fails on purpose), builds it for production and serves it;',
    '`--add-users` makes the accounts administrator (deletes every task), editor (adds tasks, deletes its own) and viewer (reads), each @example.com with the workspace\'s shared password.',
    '`bash cmd-tools-meteor-cli.sh <name>` says what the app is; `--meteor <command>` runs the framework\'s tool in the app folder of the web container,',
    '`--npm <args>` its npm, `--build` builds and serves the app again, `--restart` starts it again, `--logs` shows its log,',
    '`--counts` says what the test app holds, `--add-users` and `--cancel-users` manage the default accounts.',
    '`bash cmd-tools-testing.sh <name>` sets up webship-js with the Meteor step pack; `--run` runs the suite.',
    `For Meteor work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Only the open-source framework and its own packages: never a hosted service or a sign-in to any vendor.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
