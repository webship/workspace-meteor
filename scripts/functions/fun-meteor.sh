#!/usr/bin/env bash

# Meteor for the Webship Workspace: make an app with the framework's own tool (`meteor create
# --blaze`, the skeleton with the framework's own templates), add the test app of the step pack,
# build it for production and serve it, run the tool and its npm on it, add its accounts, and wire
# its step pack into the testing setup.
#
# Placed by `plugins.sh --install meteor` in core/scripts/plugins/meteor/functions/, where bootstrap
# sources it after the core's own functions. Everything runs in the project's container (DDEV by
# default), never on the host: the framework's tool is downloaded into the project (.meteor-tool,
# with its own Node.js and MongoDB server), the app is in app/, its production build in build/, and
# the web container serves the build and runs the database as two daemons. The router sends the
# project's address to the app; the project's Mailpit receives its mail.
#
# DDEV has no project type for Meteor, so a Meteor project is recognised by a file
# (.ddev/config.meteor.yaml, written by the builder), and four names are the ones the core's tools
# look for:
#   set_meteor_users          the default accounts               (cmd-tools-add-users.sh <project> meteor)
#   add_meteor_users          write them into the app            (the same tool, and --add-users of the builder)
#   cancel_meteor_users       remove them                        (cmd-tools-cancel-users.sh <project> meteor)
#   testing_configure_meteor  the step pack in the testing stack (cmd-tools-testing.sh <project>)

# The step pack a Meteor app is tested with, the release line it is required at, and where the test
# app comes from: the pack's site/ folder, from npm, or from the tarball or folder METEOR_STEPS_SOURCE
# names.
readonly METEOR_STEPS_PACKAGE='@webship-js/meteor-steps';
readonly METEOR_STEPS_VERSION='^2.0.0';

# The release of the framework's tool an app is made with (the release the step pack was proven on).
readonly METEOR_DEFAULT_RELEASE='3.6.4';

# The port the app's server listens on in the web container.
readonly METEOR_PORT='3000';

# The default accounts, the ones a scenario logs in as, each with the role of its name (the roles
# package): administrator adds tasks and deletes every task, editor adds tasks and deletes its own,
# viewer reads them. Accounts are configuration, created once in the app; a test suite never creates
# or deletes one. The app signs in with a user name or an address.
function set_meteor_users() {
  users=(administrator editor viewer);
  local user ;
  for user in "${users[@]}" ; do
    printf -v "user_${user}_name" '%s' "${user}" ;
    printf -v "user_${user}_mail" '%s' "${user}@example.com" ;
    printf -v "user_${user}_password" '%s' 'dD.123123ddd' ;
    printf -v "user_${user}_role" '%s' "${user}" ;
  done
}

# Is this folder a Meteor project? The builder leaves .ddev/config.meteor.yaml in it.
function meteor_is_project() {
  [ -f "${1}/.ddev/config.meteor.yaml" ] ;
}

# Was the test app of the step pack added (--install)? The builder leaves .ddev/meteor-test-app.
function meteor_is_installed() {
  [ -f "${1}/.ddev/meteor-test-app" ] ;
}

# Go to the project a tool was asked about, or say why not.
function meteor_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! meteor_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a Meteor project (it has no .ddev/config.meteor.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# What the container tool is told about the app: the router sends the project's address to the app's
# server on port 3000, and the web container runs the app and its database as daemons. The web
# container is capped at 2 GB (the production build needs about 1 GB).
function meteor_write_ddev_config() {
  local project_path="$1" release="$2";
  mkdir -p "${project_path}/.ddev" || return 1 ;
  cat > "${project_path}/.ddev/config.meteor.yaml" <<YAMLEOF
# Meteor in this project. Written by the Meteor builder of the workspace; build again rather than
# editing by hand. The web container serves no files of its own: the router sends ports 80 and 443 of
# the project's address to the app's server on port ${METEOR_PORT}. The web container runs the app (the
# production build) and its database (the MongoDB server of the framework's tool) as daemons.
web_extra_exposed_ports:
  - name: meteor
    container_port: ${METEOR_PORT}
    http_port: 80
    https_port: 443
web_extra_daemons:
  - name: mongod
    command: "bash /var/www/html/.ddev/meteor-mongod.sh"
    directory: /var/www/html
  - name: meteor
    command: "bash /var/www/html/.ddev/meteor-serve.sh"
    directory: /var/www/html
web_environment:
  - METEOR_RELEASE=${release}
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.meteor-memory.yaml" <<'YAMLEOF'
# A memory cap, so a build on a shared machine never takes more than its share.
# Written by the Meteor builder of the workspace.
services:
  web:
    mem_limit: 2g
YAMLEOF
  cat > "${project_path}/.ddev/meteor-env.sh" <<'ENVEOF'
# The framework's tool of the project (in .meteor-tool) on PATH, with its own Node.js and MongoDB
# server. Written by the Meteor builder of the workspace.
if [ "$(readlink "$HOME/.meteor" 2>/dev/null)" != /var/www/html/.meteor-tool/.meteor ]; then
  rm -rf "$HOME/.meteor"
  ln -s /var/www/html/.meteor-tool/.meteor "$HOME/.meteor"
fi
export PATH="$HOME/.meteor:$PATH"
METEOR_NODE="$(ls -d /var/www/html/.meteor-tool/.meteor/packages/meteor-tool/*/mt-os.linux.x86_64/dev_bundle/bin/node 2>/dev/null | tail -1)"
METEOR_MONGOD="$(ls -d /var/www/html/.meteor-tool/.meteor/packages/meteor-tool/*/mt-os.linux.x86_64/dev_bundle/mongodb/bin/mongod 2>/dev/null | tail -1)"
export METEOR_NODE METEOR_MONGOD
ENVEOF
  cat > "${project_path}/.ddev/meteor-mongod.sh" <<'SHEOF'
#!/usr/bin/env bash
# The database of the app: the MongoDB server the framework's tool ships, on 127.0.0.1:27017, its
# data in .mongodb of the project. Written by the Meteor builder of the workspace.
. /var/www/html/.ddev/meteor-env.sh
[ -x "$METEOR_MONGOD" ] || { sleep 5; exit 1; }
mkdir -p /var/www/html/.mongodb
exec "$METEOR_MONGOD" --dbpath /var/www/html/.mongodb --bind_ip 127.0.0.1 --port 27017 --wiredTigerCacheSizeGB 0.25 --quiet --nounixsocket
SHEOF
  cat > "${project_path}/.ddev/meteor-serve.sh" <<'SHEOF'
#!/usr/bin/env bash
# Serves the production build of the app (build/bundle) on port 3000, with the project's MongoDB and
# Mailpit. It waits for the build rather than fail. Written by the Meteor builder of the workspace.
. /var/www/html/.ddev/meteor-env.sh
cd /var/www/html/build/bundle 2>/dev/null && [ -f main.js ] && [ -d programs/server/node_modules ] || { sleep 5; exit 1; }
export PORT=3000 ROOT_URL="https://${DDEV_HOSTNAME%%,*}" MONGO_URL=mongodb://127.0.0.1:27017/meteor MAIL_URL=smtp://127.0.0.1:1025
export WEBSHIP_TEST_ACCOUNTS_FILE=/var/www/html/.ddev/meteor-accounts.json
exec "$METEOR_NODE" main.js
SHEOF
  chmod +x "${project_path}/.ddev/meteor-mongod.sh" "${project_path}/.ddev/meteor-serve.sh" ;
}

# A command in the web container, with the framework's tool on PATH and stdin closed: an open stdin
# pipe keeps some tools waiting for input when a builder runs in the background.
function meteor_exec() {
  ddev exec ". /var/www/html/.ddev/meteor-env.sh && $*" < /dev/null ;
}

# The release of the framework's tool in the project.
function meteor_release() {
  meteor_exec 'meteor --version' 2>/dev/null | sed -n 's/^Meteor //p' | tr -d '\r' ;
}

# The framework's tool, from the framework's own download (what its installer fetches), into the project.
function meteor_fetch_tool() {
  local release="$1" ;
  if [ -x .meteor-tool/.meteor/meteor ] ; then return 0 ; fi
  echo "Downloading the framework's tool ${release} (about 500 MB, 2.4 GB unpacked) into the project." ;
  ddev exec "mkdir -p /var/www/html/.meteor-tool && curl -fsSL https://static.meteor.com/packages-bootstrap/${release}/meteor-bootstrap-os.linux.x86_64.tar.gz | tar xz -C /var/www/html/.meteor-tool" < /dev/null \
    || { echo "The framework's tool ${release} could not be downloaded." ; return 1 ; } ;
}

# (Re)start the database and the app. Both daemons give up while the tool or the build is missing (as
# on the first start of a new project), so they are started again once those exist.
function meteor_restart() {
  ddev exec "supervisorctl start webextradaemons:mongod >/dev/null 2>&1; supervisorctl restart webextradaemons:meteor >/dev/null 2>&1; true" < /dev/null ;
}

# Wait until the app answers on its own port.
function meteor_wait() {
  local attempt ;
  for attempt in $(seq 1 120) ; do
    if ddev exec "curl -fsS -o /dev/null http://127.0.0.1:${METEOR_PORT}/" < /dev/null > /dev/null 2>&1 ; then
      return 0 ;
    fi
    sleep 2 ;
  done
  echo "The app did not answer; the last lines of the web container:" ;
  ddev logs -s web --tail 40 < /dev/null 2>&1 | tail -40 ;
  return 1 ;
}

# The test app of the step pack (its site/ folder) into .webship-test-app/ of the project: from the
# tarball or folder METEOR_STEPS_SOURCE names, else from npm at the release line of this plugin (npm
# runs in the web container).
function meteor_fetch_test_app() {
  local project_path="$1" dir="$1/.webship-test-app" ;
  rm -rf "${dir}" && mkdir -p "${dir}" || return 1 ;
  if [ -n "${METEOR_STEPS_SOURCE:-}" ] && [ -d "${METEOR_STEPS_SOURCE}/site" ] ; then
    cp -a "${METEOR_STEPS_SOURCE}/site/." "${dir}/" || return 1 ;
  elif [ -n "${METEOR_STEPS_SOURCE:-}" ] && [ -f "${METEOR_STEPS_SOURCE}" ] ; then
    tar -xzf "${METEOR_STEPS_SOURCE}" -C "${dir}" --strip-components=2 package/site || return 1 ;
  else
    ddev exec "cd /tmp && rm -f webship-js-meteor-steps-*.tgz && npm pack --silent '${METEOR_STEPS_PACKAGE}@${METEOR_STEPS_VERSION}' > /dev/null && tar -xzf webship-js-meteor-steps-*.tgz -C /var/www/html/.webship-test-app --strip-components=2 package/site && rm -f webship-js-meteor-steps-*.tgz" < /dev/null || return 1 ;
  fi
  [ -f "${dir}/app/server/webship-test.js" ] || { echo "The test app of ${METEOR_STEPS_PACKAGE} has no app/server/webship-test.js." ; return 1 ; } ;
}

# Add the test app of the step pack over the skeleton: the accounts and roles packages, the account
# menu, the task list, the mail settings and the fixtures (the accounts file the server reads at
# startup, a server method that fails on purpose).
function meteor_add_test_app() {
  local project_path="$1" ;
  meteor_fetch_test_app "${project_path}" || { echo "The test app could not be fetched from ${METEOR_STEPS_PACKAGE}." ; return 1 ; } ;
  meteor_exec 'cd /var/www/html/app && meteor add accounts-password accounts-ui roles check email' || return 1 ;
  cp -a "${project_path}/.webship-test-app/app/." "${project_path}/app/" || return 1 ;
  cp "${project_path}/.webship-test-app/bin/webship-test-counts.js" "${project_path}/.ddev/meteor-counts.js" || return 1 ;
  rm -rf "${project_path}/.webship-test-app" ;
  touch "${project_path}/.ddev/meteor-test-app" ;
}

# Build the app for production (meteor build) with the packages of its server, and serve the build.
function meteor_build_and_serve() {
  echo "Building the app for production (meteor build)." ;
  rm -rf build ;
  meteor_exec 'cd /var/www/html/app && meteor build --directory /var/www/html/build --server-only' || { echo "The production build failed." ; return 1 ; } ;
  meteor_exec 'cd /var/www/html/build/bundle/programs/server && meteor npm install --omit=dev --no-audit --no-fund' || return 1 ;
  meteor_restart ;
  meteor_wait ;
}

# Build a Meteor app from nothing: the container, the framework's tool, the skeleton, and with
# --install the test app of the step pack, built for production and served (with its accounts when
# asked for).
function meteor_build() {
  trim_project_name ;
  local release="${METEOR_VERSION:-${METEOR_DEFAULT_RELEASE}}" ;
  if ! [[ "${release}" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)*$ ]] ; then
    echo "--meteor-version takes a release of the framework such as ${METEOR_DEFAULT_RELEASE}, not \"${release}\"." ;
    exit 1 ;
  fi
  if ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] ; then
    echo "The project name \"${PROJECT_NAME}\" must be small letters, digits and dashes: it is the host name of the app." ;
    exit 1 ;
  fi
  if [ "${ADD_USERS}" == 'yes' ] && [ "${INSTALL}" != 'yes' ] ; then
    echo "--add-users needs --install: the accounts live in the test app." ;
    exit 1 ;
  fi
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  # A generic web server with no database container: the app's own server answers, the tool's MongoDB keeps its data.
  ddev config --project-type=generic --webserver-type=generic --docroot="" --project-name=${PROJECT_NAME} \
    --omit-containers=db --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  meteor_write_ddev_config "${project_path}" "${release}" || exit 1 ;
  ddev_up start -y || exit 1 ;

  meteor_fetch_tool "${release}" || exit 1 ;
  echo "Making the app with the framework's tool (meteor create --blaze)." ;
  meteor_exec 'cd /var/www/html && rm -rf app && meteor create --blaze app' || { echo "The framework's tool could not make the app." ; exit 1 ; } ;

  if [ "${INSTALL}" == 'yes' ] ; then
    meteor_add_test_app "${project_path}" || exit 1 ;
    meteor_build_and_serve || exit 1 ;
    if [ "${ADD_USERS}" == 'yes' ] ; then
      set_meteor_users ;
      add_meteor_users || exit 1 ;
      cd "${project_path}" || exit 1 ;
    fi
    echo "${doc_name} ${PROJECT_NAME} has been built and is served: Meteor $(meteor_release), the test app of ${METEOR_STEPS_PACKAGE}, a production build." ;
    echo "Go to https://${PROJECT_NAME}.ddev.site (its mail: https://${PROJECT_NAME}.ddev.site:8026)" ;
  else
    echo "${doc_name} ${PROJECT_NAME} is ready to build: Meteor $(meteor_release), the skeleton in app/." ;
    echo "Build and serve it with: bash cmd-tools-meteor-cli.sh ${PROJECT_NAME} --build" ;
  fi

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# Write the accounts file the server of the test app reads at startup (and deletes): only its owner
# may read it, so the password never goes on a command line. The server is restarted to read it, and
# the step waits until it did. $1 is add or cancel.
function meteor_write_accounts() {
  local action="$1" user n m g list="" first p ;
  for user in "${users[@]}" ; do
    n="user_${user}_name"; m="user_${user}_mail"; g="user_${user}_role";
    if [ "${action}" == 'add' ] ; then
      list="${list:+${list},}{\"username\":\"${!n}\",\"email\":\"${!m}\",\"role\":\"${!g:-${user}}\"}" ;
    else
      list="${list:+${list},}\"${!n}\"" ;
    fi
  done
  first="${users[0]}" ; p="user_${first}_password" ;
  local password_json ;
  password_json="$(printf '%s' "${!p}" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))')" ;
  if [ "${action}" == 'add' ] ; then
    (umask 077 ; printf '{"password":%s,"add":[%s]}\n' "${password_json}" "${list}" > .ddev/meteor-accounts.json) || return 1 ;
  else
    (umask 077 ; printf '{"remove":[%s]}\n' "${list}" > .ddev/meteor-accounts.json) || return 1 ;
  fi
  meteor_restart ;
  meteor_wait || return 1 ;
  local attempt ;
  for attempt in $(seq 1 30) ; do
    [ -f .ddev/meteor-accounts.json ] || return 0 ;
    sleep 1 ;
  done
  rm -f .ddev/meteor-accounts.json ;
  echo "The server of the app did not read the accounts file." ;
  return 1 ;
}

# Write the default accounts into the app; an account that is there already gets its address, role
# and password back. The app must have the test app (--install) and be built.
function add_meteor_users() {
  meteor_enter_project || return 1 ;
  if ! meteor_is_installed . ; then
    echo "${doc_name}/${PROJECT_NAME} was built without --install: it has no test app, so no accounts." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 1 ;
  fi
  local user m n g ;
  for user in "${users[@]}" ; do
    n="user_${user}_name"; m="user_${user}_mail"; g="user_${user}_role";
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!n}";
    echo "          Email: ${!m}";
    echo "           Role: ${!g:-${user}}";
    echo " ================================================================= ";
  done
  echo "The password is the workspace's shared test password." ;
  meteor_write_accounts add ;
  local rc=$? ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${rc} ;
}

# Remove the default accounts from the app.
function cancel_meteor_users() {
  meteor_enter_project || return 1 ;
  if ! meteor_is_installed . ; then
    echo "${doc_name}/${PROJECT_NAME} was built without --install: it has no test app, so no accounts." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 1 ;
  fi
  meteor_write_accounts cancel ;
  local rc=$? ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${rc} ;
}

# What the test app holds, one line each: the accounts (user name, address, role) and the number of tasks.
function meteor_counts() {
  meteor_exec 'cd /var/www/html/build/bundle/programs/server && MONGO_URL=mongodb://127.0.0.1:27017/meteor "$METEOR_NODE" /var/www/html/.ddev/meteor-counts.js' ;
}

# What cmd-tools-meteor-cli.sh does: the first of --meteor, --npm, --build, --restart, --logs,
# --counts, --add-users, --cancel-users that was asked for; with none of them, what the app is.
function meteor_cli_tool() {
  trim_project_name ;
  meteor_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || exit 1 ;
  fi

  if [ ! "${METEOR}" == '_none_' ] ; then
    # Unquoted on purpose: --meteor "list" is a command and its arguments.
    meteor_exec "cd /var/www/html/app && meteor ${METEOR}" ;
    exit $? ;
  fi
  if [ ! "${NPM}" == '_none_' ] ; then
    meteor_exec "cd /var/www/html/app && meteor npm ${NPM}" ;
    exit $? ;
  fi

  if [ "${BUILD}" == 'yes' ] ; then
    meteor_build_and_serve || exit 1 ;
    echo "Meteor $(meteor_release): the new production build is served at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${RESTART}" == 'yes' ] ; then
    meteor_restart ;
    meteor_wait || exit 1 ;
    echo "Meteor $(meteor_release): served again at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${LOGS}" == 'yes' ] ; then
    ddev logs -s web --tail 100 < /dev/null ;
  elif [ "${COUNTS}" == 'yes' ] ; then
    if ! meteor_is_installed . ; then echo "${doc_name}/${PROJECT_NAME} was built without --install: it has no test app." ; exit 1 ; fi
    meteor_counts || exit 1 ;
  elif [ "${ADD_USERS}" == 'yes' ] ; then
    set_meteor_users ;
    add_meteor_users || exit 1 ;
  elif [ "${CANCEL_USERS}" == 'yes' ] ; then
    set_meteor_users ;
    cancel_meteor_users || exit 1 ;
  else
    echo "${doc_name}/${PROJECT_NAME}: Meteor $(meteor_release) at https://${PROJECT_NAME}.ddev.site" ;
    echo "" ;
    if meteor_is_installed . ; then echo "Test app: ${METEOR_STEPS_PACKAGE}" ; else echo "Test app: none (the skeleton only)" ; fi
    if [ -f build/bundle/main.js ] ; then
      echo "Production build: build/bundle, built $(date -r build/bundle/main.js '+%Y-%m-%d %H:%M')" ;
    else
      echo "Production build: none yet; build it with --build" ;
    fi
    echo "Served: $(ddev exec "curl -fsS -o /dev/null http://127.0.0.1:${METEOR_PORT}/" < /dev/null > /dev/null 2>&1 && echo 'answering' || echo 'not answering: serve it again with --restart, or build it with --build')" ;
    if meteor_is_installed . && [ -f build/bundle/main.js ] ; then
      echo "Holds:" ;
      meteor_counts ;
    fi
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of a Meteor project. The core's testing_configure calls this in
# the project folder once webship-js is scaffolded and before the dependencies are installed; for a
# project that is not Meteor it changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own,
# gives cucumber.js the tags that keep the pack's assertions that must fail out of a normal run, the
# address of the mail catcher, and the users registry of the default accounts (a handle a scenario
# reads, mapped to an account), and writes a first feature when the project has none of its own.
# Every part is skipped when it is already there, so a second run adds what the first missed and never
# resets a suite. The suite is the project's (its package.json, cucumber.js and tests/ are next to
# app/, not in it).
function testing_configure_meteor() {
  local project_path="$1";
  meteor_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Meteor: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the Meteor step pack (${METEOR_STEPS_PACKAGE} ${METEOR_STEPS_VERSION}).";
  set_meteor_users ;
  local registry="" user user_mail user_password ;
  for user in "${users[@]}" ; do
    user_mail="user_${user}_mail"; user_password="user_${user}_password";
    registry="${registry}${user}|${!user_mail}|${!user_password}"$'\n' ;
  done

  local site_name ;
  site_name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "${project_path}/.ddev/config.yaml" | head -n 1)" ;

  python3 - "${project_path}" "${METEOR_STEPS_PACKAGE}" "${METEOR_STEPS_VERSION}" 'CMS' "${registry}" "https://${site_name:-${PROJECT_NAME}}.ddev.site" <<'PYEOF' || return 1
import json, re, sys

project, pack, version, prefix, registry, address = sys.argv[1:7]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=4) + '\n')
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
    print('  cucumber.js: the step definitions of %s' % pack)

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  cucumber.js: the tags that keep the assertions that must fail out of a normal run')

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the users registry to.")
pad = world.group(1) + '  '
additions = []
if not re.search(r"^[ \t]*mailUrl:", src, re.M):
    additions += [
        pad + "// The web API of the mail catcher that receives the mail of the app (the project's Mailpit, port 8026).",
        pad + "mailUrl: process.env.MAIL_URL || '%s:8026'," % address,
    ]
    print('  cucumber.js: the address of the mail catcher')
if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
    rows = [r.split('|') for r in registry.splitlines() if r.strip()]
    additions += [
        pad + "// The users registry: a handle a scenario reads, mapped to an account of the app (the default accounts:",
        pad + "// cmd-tools-meteor-cli.sh --add-users). Override one with %s_<HANDLE>_USERNAME, _EMAIL and _PASSWORD." % prefix,
        pad + "users: {",
    ]
    for handle, mail, password in rows:
        env = '%s_%s' % (prefix, handle.upper())
        additions.append(pad + "  %s: { username: process.env.%s_USERNAME || '%s', email: process.env.%s_EMAIL || '%s', password: process.env.%s_PASSWORD || '%s' }," % (handle, env, handle, env, mail, env, password))
    additions.append(pad + "},")
    print('  cucumber.js: the users registry (%s)' % ', '.join(r[0] for r in rows))
if additions:
    src = src[:world.end()] + '\n' + '\n'.join(additions) + src[world.end():]

# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the site's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  cucumber.js: the address of the site (%s)' % address)

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the app yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/meteor/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the page, the login, the accounts in their roles and the live data" ;
  fi

  # The scenarios log in as the default accounts: make sure an app with the test app has them.
  if meteor_is_installed "${project_path}" ; then
    if ( cd "${project_path}" && meteor_write_accounts add > /dev/null 2>&1 ) ; then
      echo "  the default accounts are in the app (${users[*]})" ;
    else
      echo "  the default accounts could not be written: add them with cmd-tools-meteor-cli.sh ${PROJECT_NAME:-<name>} --add-users" ;
    fi
  else
    echo "  the app was built without --install: it has no test app, and the step pack's scenarios need it" ;
  fi
}
