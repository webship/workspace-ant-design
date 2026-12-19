#!/usr/bin/env bash

# Ant Design for the Webship Workspace: make an app of the Ant Design component set in containers (React
# with Vite, the component set at a pinned release), add the test app of the step pack (an admin demo of
# a form, pickers, a table, windows, messages, tabs, menus and uploads), build it and serve it, run npm on
# it, and wire its step pack into the testing setup.
#
# Placed by `plugins.sh --install ant-design` in core/scripts/plugins/ant-design/functions/, where
# bootstrap sources it after the core's own functions. Everything runs in the project's container (DDEV
# by default), never on the host: the app is the project folder (package.json, index.html, src/), its
# build in dist/, and the web container serves it as a daemon with the small server of the step pack.
# The router sends the project's address to it.
#
# DDEV has no project type for an app of a component set, so the project is recognised by a file
# (.ddev/config.ant-design.yaml, written by the builder), and four names are the ones the core's tools
# look for. The plugin's name has a dash: the core turns it into an underscore for the users lists and
# the hooks, but cmd-tools-cancel-users.sh looks for the name as given (webship/workspace#1154), so the
# three users functions answer under both names:
#   set_ant_design_users          an empty list: the app has no accounts   (cmd-tools-add-users.sh <project> ant-design)
#   add_ant_design_users          says so, and adds nothing                (the same tool)
#   cancel_ant_design_users       says so, and removes nothing             (cmd-tools-cancel-users.sh <project> ant-design)
#   testing_configure_ant_design  the step pack in the testing stack       (cmd-tools-testing.sh <project>)

# The step pack an app is tested with, the release line it is required at, and where the test app
# comes from: the pack's site/ folder, from npm, or from the tarball or folder ANT_DESIGN_STEPS_SOURCE
# names.
readonly ANT_DESIGN_STEPS_PACKAGE='@webship-js/ant-design-steps';
readonly ANT_DESIGN_STEPS_VERSION='^2.0.0';

# The release of the component set an app is made with (the release the step pack was proven on).
readonly ANT_DESIGN_DEFAULT_RELEASE='6.7.4';

# The port the app's server listens on in the web container.
readonly ANT_DESIGN_PORT='6143';

# The app has no accounts: nobody signs in. The list is empty, so the core's tools find the plugin's
# list and add or remove nothing.
function set_ant_design_users() {
  users=();
}

# Is this folder an app of this plugin? The builder leaves .ddev/config.ant-design.yaml in it.
function ant_design_is_project() {
  [ -f "${1}/.ddev/config.ant-design.yaml" ] ;
}

# Was the test app of the step pack added (--install)? It brings its Users page.
function ant_design_is_installed() {
  [ -f "${1}/src/pages/UsersPage.jsx" ] ;
}

# Go to the project a tool was asked about, or say why not.
function ant_design_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! ant_design_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not an Ant Design project (it has no .ddev/config.ant-design.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# What the container tool is told about the app: the router sends the project's address to the app's
# server on port 6143, which the web container runs as a daemon. The web container is capped at 1 GB
# (the build needs about 300 MB).
function ant_design_write_ddev_config() {
  local project_path="$1" release="$2";
  mkdir -p "${project_path}/.ddev" || return 1 ;
  cat > "${project_path}/.ddev/config.ant-design.yaml" <<YAMLEOF
# An app of the Ant Design component set in this project. Written by the Ant Design builder of the
# workspace; build again rather than editing by hand. The web container serves no files of its own:
# the router sends ports 80 and 443 of the project's address to the app's server on port
# ${ANT_DESIGN_PORT}, which the web container runs as a daemon.
web_extra_exposed_ports:
  - name: app
    container_port: ${ANT_DESIGN_PORT}
    http_port: 80
    https_port: 443
web_extra_daemons:
  - name: app
    command: "bash /var/www/html/.ddev/ant-design-serve.sh"
    directory: /var/www/html
web_environment:
  - ANT_DESIGN_RELEASE=${release}
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.ant-design-memory.yaml" <<'YAMLEOF'
# A memory cap, so a build on a shared machine never takes more than its share.
# Written by the Ant Design builder of the workspace.
services:
  web:
    mem_limit: 1g
YAMLEOF
  cat > "${project_path}/.ddev/ant-design-serve.sh" <<SHEOF
#!/usr/bin/env bash
# Serves the app on port ${ANT_DESIGN_PORT}: its build (dist/) with the small server of the step pack
# (node:http only; it answers the uploads of the test app and keeps nothing). It waits for the build
# rather than fail. Written by the Ant Design builder of the workspace.
cd /var/www/html && [ -f dist/index.html ] && [ -f serve.mjs ] || { sleep 5; exit 1; }
export PORT=${ANT_DESIGN_PORT} HOST=0.0.0.0 ROOT=/var/www/html/dist
exec node serve.mjs
SHEOF
  chmod +x "${project_path}/.ddev/ant-design-serve.sh" ;
}

# A command in the web container, with stdin closed: an open stdin pipe keeps some tools waiting for
# input when a builder runs in the background.
function ant_design_exec() {
  ddev exec "$*" < /dev/null ;
}

# The release of the component set in the project.
function ant_design_release() {
  ant_design_exec "node -p \"require('/var/www/html/node_modules/antd/package.json').version\"" 2>/dev/null | tr -d '\r' ;
}

# Start the app's server again.
function ant_design_restart() {
  ddev exec "supervisorctl restart webextradaemons:app >/dev/null 2>&1; true" < /dev/null ;
}

# Wait until the app's server answers on its own port.
function ant_design_wait() {
  local attempt ;
  for attempt in $(seq 1 120) ; do
    if ddev exec "curl -fsS -o /dev/null http://127.0.0.1:${ANT_DESIGN_PORT}/api/health" < /dev/null > /dev/null 2>&1 ; then
      return 0 ;
    fi
    sleep 2 ;
  done
  echo "The app did not answer; the last lines of the web container:" ;
  ddev logs -s web --tail 40 < /dev/null 2>&1 | tail -40 ;
  return 1 ;
}

# The test app of the step pack (its site/ folder) into .webship-test-app/ of the project: from the
# tarball or folder ANT_DESIGN_STEPS_SOURCE names, else from npm at the release line of this plugin
# (npm runs in the web container).
function ant_design_fetch_test_app() {
  local project_path="$1" dir="$1/.webship-test-app" ;
  rm -rf "${dir}" && mkdir -p "${dir}" || return 1 ;
  if [ -n "${ANT_DESIGN_STEPS_SOURCE:-}" ] && [ -d "${ANT_DESIGN_STEPS_SOURCE}/site" ] ; then
    tar -C "${ANT_DESIGN_STEPS_SOURCE}/site" --exclude=./node_modules --exclude=./dist -cf - . | tar -xf - -C "${dir}" || return 1 ;
  elif [ -n "${ANT_DESIGN_STEPS_SOURCE:-}" ] && [ -f "${ANT_DESIGN_STEPS_SOURCE}" ] ; then
    tar -xzf "${ANT_DESIGN_STEPS_SOURCE}" -C "${dir}" --strip-components=2 package/site || return 1 ;
  else
    ddev exec "cd /tmp && rm -f webship-js-ant-design-steps-*.tgz && npm pack --silent '${ANT_DESIGN_STEPS_PACKAGE}@${ANT_DESIGN_STEPS_VERSION}' > /dev/null && tar -xzf webship-js-ant-design-steps-*.tgz -C /var/www/html/.webship-test-app --strip-components=2 package/site && rm -f webship-js-ant-design-steps-*.tgz" < /dev/null || return 1 ;
  fi
  [ -f "${dir}/src/main.jsx" ] && [ -f "${dir}/serve.mjs" ] || { echo "The test app of ${ANT_DESIGN_STEPS_PACKAGE} has no src/main.jsx or serve.mjs." ; return 1 ; } ;
}

# A first page of an app with no pages of the step pack: one card, a button and a message, to build
# on.
function ant_design_write_starter() {
  local project_path="$1" ;
  rm -rf "${project_path}/src" && mkdir -p "${project_path}/src" || return 1 ;
  cat > "${project_path}/src/main.jsx" <<'JSXEOF'
// The first page of the app, written by the Ant Design builder of the Webship Workspace. Replace it with
// the pages of your app.
import React from 'react';
import { createRoot } from 'react-dom/client';
import { App, Button, Card, ConfigProvider, Layout, Typography } from 'antd';

function Home() {
  const { message } = App.useApp();
  return (
    <Layout style={{ minHeight: '100vh', padding: 24 }}>
      <main>
        <Typography.Title level={2}>Home</Typography.Title>
        <Card title="Welcome" style={{ maxWidth: 480 }}>
          <Typography.Paragraph>This app is ready for your pages.</Typography.Paragraph>
          <Button type="primary" onClick={() => message.success('Hello')}>Say hello</Button>
        </Card>
      </main>
    </Layout>
  );
}

createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <ConfigProvider>
      <App>
        <Home />
      </App>
    </ConfigProvider>
  </React.StrictMode>,
);
JSXEOF
}

# Put the app in the project: the test app of the step pack (--install), or its frame (the package,
# the server, the build settings) with a first page of its own; the component set pinned to the
# release asked for.
function ant_design_add_app() {
  local project_path="$1" release="$2" install="$3" ;
  ant_design_fetch_test_app "${project_path}" || { echo "The test app could not be fetched from ${ANT_DESIGN_STEPS_PACKAGE}." ; return 1 ; } ;
  rm -rf "${project_path}/src" ;
  cp -a "${project_path}/.webship-test-app/." "${project_path}/" || return 1 ;
  rm -rf "${project_path}/.webship-test-app" ;
  if [ "${install}" != 'yes' ] ; then
    ant_design_write_starter "${project_path}" || return 1 ;
  fi
  python3 - "${project_path}/package.json" "${release}" <<'PYEOF' || return 1
import json, os, sys
path, release = sys.argv[1:3]
pkg = json.load(open(path))
if pkg.get('dependencies', {}).get('antd') != release:
    pkg.setdefault('dependencies', {})['antd'] = release
    json.dump(pkg, open(path, 'w'), indent=2)
    open(path, 'a').write('\n')
    # The lock file holds the step pack's release: another release resolves afresh.
    lock = os.path.join(os.path.dirname(path), 'package-lock.json')
    if os.path.exists(lock):
        os.remove(lock)
PYEOF
}

# Build the app and serve it.
function ant_design_build_and_serve() {
  echo "Building the app." ;
  ant_design_exec 'cd /var/www/html && rm -rf dist && npx vite build --logLevel warn' \
    || { echo "The build failed." ; return 1 ; } ;
  ant_design_restart ;
  ant_design_wait ;
}

# Build an app from nothing: the container, the app with the component set at a pinned release, with
# --install the test app of the step pack, built and served.
function ant_design_build() {
  trim_project_name ;
  local release="${ANTD_VERSION:-${ANT_DESIGN_DEFAULT_RELEASE}}" ;
  if ! [[ "${release}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ; then
    echo "--antd-version takes a release of the component set such as ${ANT_DESIGN_DEFAULT_RELEASE}, not \"${release}\"." ;
    exit 1 ;
  fi
  if ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] ; then
    echo "The project name \"${PROJECT_NAME}\" must be small letters, digits and dashes: it is the host name of the app." ;
    exit 1 ;
  fi
  [ "${ADD_USERS}" == 'yes' ] && echo "--add-users: the app has no accounts; nothing is added." ;
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  # A generic web server with no database container: the app's own server answers.
  ddev config --project-type=generic --webserver-type=generic --docroot="" --project-name=${PROJECT_NAME} \
    --omit-containers=db --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  ant_design_write_ddev_config "${project_path}" "${release}" || exit 1 ;
  ddev_up start -y || exit 1 ;

  ant_design_add_app "${project_path}" "${release}" "${INSTALL}" || exit 1 ;
  echo "Installing the app (the component set at ${release})." ;
  ant_design_exec 'cd /var/www/html && npm install --no-audit --no-fund' || { echo "npm could not install the app." ; exit 1 ; } ;
  ant_design_build_and_serve || exit 1 ;

  if [ "${INSTALL}" == 'yes' ] ; then
    echo "${doc_name} ${PROJECT_NAME} has been built and is served: Ant Design $(ant_design_release), the test app of ${ANT_DESIGN_STEPS_PACKAGE}." ;
  else
    echo "${doc_name} ${PROJECT_NAME} has been built and is served: Ant Design $(ant_design_release), with a first page (add yours in src/)." ;
  fi
  echo "Go to https://${PROJECT_NAME}.ddev.site" ;

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The app has no accounts: say so, and add nothing.
function add_ant_design_users() {
  echo "The Ant Design app has no accounts: nobody signs in, so there is nothing to add." ;
  return 0 ;
}

# The app has no accounts: say so, and remove nothing.
function cancel_ant_design_users() {
  echo "The Ant Design app has no accounts: nobody signs in, so there is nothing to remove." ;
  return 0 ;
}

# The same three under the plugin's own name: cmd-tools-cancel-users.sh looks for cancel_<list>_users with
# the list's name as given (ant-design), while the other tools turn its dash into an underscore
# (webship/workspace#1154).
function set_ant-design_users() { set_ant_design_users "$@" ; }
function add_ant-design_users() { add_ant_design_users "$@" ; }
function cancel_ant-design_users() { cancel_ant_design_users "$@" ; }

# What the build serves (its files with their sizes) and the server's answer: to compare test runs.
function ant_design_files() {
  ant_design_exec "cd /var/www/html/dist && find . -type f -printf '%p %s\n' | sort; curl -fsS http://127.0.0.1:${ANT_DESIGN_PORT}/api/health; echo" ;
}

# What cmd-tools-ant-design-cli.sh does: the first of --npm, --build, --restart, --logs, --files that was
# asked for; with none of them, what the app is.
function ant_design_cli_tool() {
  trim_project_name ;
  ant_design_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || exit 1 ;
  fi

  if [ ! "${NPM}" == '_none_' ] ; then
    # Unquoted on purpose: --npm "ls antd" is a command and its arguments.
    ant_design_exec "cd /var/www/html && npm ${NPM}" ;
    exit $? ;
  fi

  if [ "${BUILD}" == 'yes' ] ; then
    ant_design_build_and_serve || exit 1 ;
    echo "Ant Design $(ant_design_release): served again at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${RESTART}" == 'yes' ] ; then
    ant_design_restart ;
    ant_design_wait || exit 1 ;
    echo "Ant Design $(ant_design_release): served again at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${LOGS}" == 'yes' ] ; then
    ddev logs -s web --tail 100 < /dev/null ;
  elif [ "${FILES}" == 'yes' ] ; then
    ant_design_files || exit 1 ;
  else
    echo "${doc_name}/${PROJECT_NAME}: Ant Design $(ant_design_release) at https://${PROJECT_NAME}.ddev.site" ;
    echo "" ;
    if ant_design_is_installed . ; then echo "Pages: the test app of ${ANT_DESIGN_STEPS_PACKAGE}" ; else echo "Pages: a first page (add yours in src/)" ; fi
    if [ -f dist/index.html ] ; then
      echo "Build: dist/, built $(date -r dist/index.html '+%Y-%m-%d %H:%M')" ;
    else
      echo "Build: none yet; build it with --build" ;
    fi
    echo "Answering: $(ddev exec "curl -fsS -o /dev/null http://127.0.0.1:${ANT_DESIGN_PORT}/api/health" < /dev/null > /dev/null 2>&1 && echo 'yes' || echo 'no: serve it again with --restart, or build it with --build')" ;
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of an Ant Design project. The core's testing_configure calls this
# in the project folder once webship-js is scaffolded and before the dependencies are installed; for a
# project that is not one of this plugin it changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own,
# gives cucumber.js the tags that keep the pack's assertions that must fail out of a normal run, an
# empty users registry (the app has no accounts) and the address of the app, and writes a first feature
# when the project has none of its own. Every part is skipped when it is already there, so a second run
# adds what the first missed and never resets a suite. The suite is the project's: its package.json is
# the app's, a CommonJS package, so the cucumber.js of the scaffold loads as it is.
function testing_configure_ant_design() {
  local project_path="$1";
  ant_design_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Ant Design: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the Ant Design step pack (${ANT_DESIGN_STEPS_PACKAGE} ${ANT_DESIGN_STEPS_VERSION}).";
  local site_name ;
  site_name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "${project_path}/.ddev/config.yaml" | head -n 1)" ;

  python3 - "${project_path}" "${ANT_DESIGN_STEPS_PACKAGE}" "${ANT_DESIGN_STEPS_VERSION}" "https://${site_name:-${PROJECT_NAME}}.ddev.site" <<'PYEOF' || return 1
import json, os, re, sys

project, pack, version, address = sys.argv[1:5]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=2) + '\n')
    print('  package.json: %s %s' % (pack, version))

cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  %s: the step definitions of %s' % (os.path.basename(cucumber_file), pack))

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  %s: the tags that keep the assertions that must fail out of a normal run' % os.path.basename(cucumber_file))

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the users registry to.")
if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
    pad = world.group(1) + '  '
    src = src[:world.end()] + '\n' + pad + '// The app has no accounts: nobody signs in.\n' + pad + 'users: {},' + src[world.end():]
    print('  %s: an empty users registry (the app has no accounts)' % os.path.basename(cucumber_file))

# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the app's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  %s: the address of the app (%s)' % (os.path.basename(cucumber_file), address))

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the app yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/ant-design/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the menu, the form, the table and a window" ;
  fi
  if ! ant_design_is_installed "${project_path}" ; then
    echo "  the app was built without --install: it has none of the step pack's pages, and site.feature needs them" ;
  fi
}
