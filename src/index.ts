/**
 * Ant Design for Webship Workspace: a platform plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the CLI tool in the sites
 * folders, their functions and argparse under core/scripts/plugins/ant-design/ (with the first feature of an app),
 * and its AI items (ai/ in this package) in the folder of their kind: the agents in AI Agents, the skill in AI Skills,
 * the command in AI Commands, the prompts in AI Prompts. The dashboard needs nothing drawn for it: the builder is in
 * the Build list because it is a cmd-*-project.sh, the row menus are the core's, the AI items are listed like any
 * other. What register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/**
 * The plugin's name. An Ant Design app is a DDEV project of type generic: the plugin claims it with
 * .ddev/config.ant-design.yaml, and the core's tools call its functions under ant_design (and ant-design).
 */
export const PLATFORM = 'ant-design';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-ant-design-project.sh', 'cmd-tools-ant-design-cli.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['ant-design-site-builder', 'ant-design-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['ant-design-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['ant-design-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['ant-design-build-and-test', 'ant-design-scenarios-for-an-area'];

/** What the assistant is told about Ant Design in this workspace. */
export function assistantContext(): string {
  return [
    'Ant Design (a plugin, @webship.co/workspace-ant-design): an app of the component set is built with',
    '`bash cmd-ant-design-project.sh <name> --install` from a sites folder (dev, test, sandboxes, demos):',
    'React with Vite and the component set (release 6.7.4 by default, with `--antd-version`),',
    'in a DDEV project of type generic (the web container capped at 1 GB), built and served at https://<name>.ddev.site.',
    '`--install` adds the test app of the step pack @webship-js/ant-design-steps (an admin demo: a sign-up form, pickers,',
    'the "Team members" table, windows, messages, tabs, menus and uploads); without it the app has a first page to build on.',
    'The app has no accounts: nobody signs in, and --add-users adds nothing.',
    '`bash cmd-tools-ant-design-cli.sh <name>` says what the app is; `--npm <args>` runs npm in its folder of the web container,',
    '`--build` builds and serves it again, `--restart` starts its server again, `--logs` shows its log, `--files` lists what its build serves.',
    '`bash cmd-tools-testing.sh <name>` sets up webship-js with the Ant Design step pack; `--run` runs the suite.',
    `For Ant Design work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Only the open-source component set: never a hosted service, a paid package or a sign-in to any vendor.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
