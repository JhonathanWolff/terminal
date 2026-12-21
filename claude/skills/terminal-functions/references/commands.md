# Comandos do terminal (gerado por scripts/sync.sh - nao editar)

## Dataform

### dt_config
Prepare a Dataform project for testing in the 'test' schema
Usage: dt_config [--branch <name>]
  --branch  branch name (created as test/<name>). Without it asks (read).
Same setup as dt_init (npmrc, npm i, init-creds), then runs dt_rename (schema -> test),
creates test/<name>, compiles and commits 'Database Rename' if it compiles.

### dt_init
Initialize a Dataform project
Usage: dt_init
Recreates node_modules, sets up .npmrc (@datasync registry + Artifact Registry auth), npm i,
dataform init-creds, fixes 'for (idTable in' in .sqlx files and git-ignores .df-credentials.json.

### dt_link_lib
Use the local @datasync/dataform_package via npm link
Usage: dt_link_lib
Unlinks, removes node_modules/package-lock and runs npm link. Then remove the package from package.json and run npm i.

### dt_log
Show Dataform compilation errors
Usage: dt_log [--region <r>] [--project <p>] [--repository <repo>] [--out <file>]
  Without a flag, picks it (fzf). Fetches compilationResults with errors from the API.
  --out  writes the JSON to <file> and prints it (no nvim). Without it opens a temp file in nvim.

### dt_querys
Save the compiled Dataform queries
Usage: dt_querys
Runs dataform compile --json and writes each table to ./compiled/<table>.sql.

### dt_rename
Switch the schema of Dataform files to 'test'
Usage: dt_rename [dir]
  [dir]  optional, default '.'. Changes *.js, *.sqlx and *.txt files that have a config {} block:
replaces or adds schema:"test". Edits files in place (no backup).

### dtc
Save the compiled Dataform queries (full name)
Usage: dtc
Like dt_querys, but writes ./compiled/<project>.<schema>.<table>.sql and adds compiled/ to .gitignore.

## Docker

### dcc
Open bash in a running container
Usage: dcc [--container <name>] [--command <cmd>]
  --container  without it lists running containers (fzf).
  --command    runs the command with docker exec (non-interactive) instead of an interactive bash.

### docker_run_rm_terminal
Run a throwaway container from an image with bash
Usage: docker_run_rm_terminal <image>
  <image>  required. Docker image (e.g. python:3.12)
Runs: docker run --rm -it --entrypoint bash <image>. Container is removed on exit.

## Files

### avro_open
Print the records of an avro file as JSON
Usage: avro_open <file.avro>
  <file.avro>  required. Path relative to the current directory.
One JSON record per line. Requires python3 with fastavro.

### count_word
Word frequency of a file
Usage: count_word <file>
  <file>  required. Output: count + word, most to least frequent.

### crl_to_lf
Convert CRLF to LF recursively
Usage: crl_to_lf
Runs dos2unix on every file (fd -t f) from the current directory. Modifies files in place.

## GCP

### appsflyer_url
Decode an AppsFlyer report URL
Usage: appsflyer_url "<url>"
  "<url>"  required, in double quotes (because of &). -h shows the script help.

### cloudbuild_publish_new
Run Cloud Build triggers with _FORCE_BUILD=true
Usage: cloudbuild_publish_new [branch] [--branch <b>] [--projects <p1,p2>] [--triggers <t1,t2>]
Same flags as cloudbuild_republish, but passes --substitutions=_FORCE_BUILD=true. Does not work for tegra projects.

### cloudbuild_republish
Run Cloud Build triggers across projects
Usage: cloudbuild_republish [branch] [--branch <b>] [--projects <p1,p2>] [--triggers <t1,t2>]
  [branch]    optional, default main (same as --branch).
  --projects  comma list. Without it picks projects (fzf multi).
  --triggers  comma list. Without it picks triggers on the first project (fzf multi).
Non-interactive: pass --projects and --triggers (no TTY and missing flag = error).
Runs the same triggers in every project. Region us-central1 (southamerica-east1 for tegrainc projects).

### cloudfunction_collectionids
List Cloud Function collection ids
Usage: cloudfunction_collectionids [--project <p>]
  --project  without it picks (fzf, excludes datarepository).
Runs list_collectionid.py.

### credentials_get_document
Download a decrypted Firestore document into cred.json
Usage: credentials_get_document <firestore_path> --project=<PROJECT_ID>
Runs firestore_get_document with -d, writes cred.json and adds cred.json to .gitignore.

### firestore_clone_tree
Clone a Firestore tree
Usage: firestore_clone_tree --project=<PROJECT_ID> --path=<path> [--database=<db>]
  --database  optional, default (default)
  -h          script help (clone_tree.py)

### firestore_get_document
Read a Firestore document
Usage: firestore_get_document <firestore_path> --project=<PROJECT_ID> [-d]
  -d  decrypt the content
  -h  script help (getDocument.py)

### firestore_send_document
Send a JSON file as a Firestore document
Usage: firestore_send_document <firestore_path> [--file <f>] [--project <p>]
  <firestore_path>  required. E.g. collection/document
  --file     JSON file (relative to the current directory or absolute). Without it picks (fzf).
  --project  without it picks (fzf).
Runs send_document.py.

### gce_connect
SSH into a Compute Engine VM
Usage: gce_connect [--project <p>] [--instance <name>] [--command <cmd>]
  --project   without it picks (fzf).
  --instance  without it picks a RUNNING instance (fzf).
  --command   runs the command over ssh and exits (non-interactive).

### gcp_auth
Redo gcloud and ADC login
Usage: gcp_auth [project]
  [project]  optional. If given, runs gcloud auth login and application-default login for that project (--no-launch-browser on the first).
Always revokes all credentials first.

### gcp_change_project
Switch the gcloud project and the ADC quota project
Usage: gcp_change_project <project>
  <project>  required. Clears the screen at the end.

### gcp_curl_post
Authenticated POST to a Cloud Function with saved payloads
Usage: gcp_curl_post [-n <file>] [-r <region>] [-s] [--project <p>] [--region <r>] [--url <url>] [--payload <f1,f2>] [--no-edit]
  -n <file>    opens ~/.payloads/<file> in nvim (create/edit a payload)
  -r <region>  region (default us-central1; same as --region)
  -s           picks the body of a Cloud Scheduler POST job (fzf, preview decodes base64 to json)
  --project    project id. Without it picks (fzf).
  --url        function URL. Without it picks (fzf).
  --payload    comma list of files in ~/.payloads (or absolute paths). Without it picks (fzf multi).
  --no-edit    do not open nvim on each payload (never opens it without a TTY).
Non-interactive: --project --url --payload. POSTs each payload with an identity token.

### gcp_function_copy_envs
Export the env vars of a Cloud Function
Usage: gcp_function_copy_envs [--project <p>] [--function <name>] [--region <r>]
  Without a flag, picks it (fzf). Writes the variables to gcp_env.json in the current directory
  and copies a python loader snippet to the clipboard.

### gcp_impersonate
ADC login impersonating a service account
Usage: gcp_impersonate [--projects <p1,p2>] [--sa <email>]
  --projects  comma list. Without it picks (fzf).
  --sa        service account email (used for every project). Without it picks per project (fzf).
Runs gcloud auth application-default login --impersonate-service-account.

### gcp_sa_sheets_credentials
Activate a service account from a key JSON
Usage: gcp_sa_sheets_credentials <file.json>
  <file.json>  required. SA key, relative to the current directory.
Revokes current auth and ADC and activates the SA (client_email from the JSON).

### iam_add
Add IAM roles to users/SAs across projects
Usage: iam_add [-u] [--projects <p1,p2>] [--roles <r1,r2>] [--users <u1,u2>] [--sa <u1,u2>]
  -u          clears and rebuilds the roles cache (gcp_roles.json)
  --projects  comma list. Without it picks (fzf multi).
  --roles     comma list of role names (roles/viewer,...). Without it picks (fzf multi).
  --users     comma list of emails. Without it asks (read).
  --sa        comma list of the --users that are service accounts. Without a TTY, others are users.
Emails matching wppmediaservices|cherry|fbiz|wppmedia|wppcommerce are always users.
Non-interactive: --projects --roles --users [--sa].

### kms_decrypt
Decrypt a file with KMS
Usage: kms_decrypt <file> --project=<PROJECT_ID> [-r]
  -r  replace the content of the original file
  -h  script help (decrypt.py)

### kms_encrypt
Encrypt a file with KMS
Usage: kms_encrypt <file> --project=<PROJECT_ID> [-r]
  -r  replace the content of the original file
  -h  script help (encrypt.py)

### magrathea_tester
magrathea_package_tester container
Usage: magrathea_tester
Configures docker for Artifact Registry and runs the magrathea_package_tester image with the current directory mounted at /app.

### run_report
Trigger a Magrathea report via run_report.py
Usage: run_report [project] [--project <p>]
  [project]  optional. Without it, picks the project (fzf, excludes datarepository).
INTERACTIVE ONLY (run_report.py asks dates/report/collection). For automation use run_report_v2 with flags.
Generates report_tmp.json and publishes to the magrathea-queue-manager topic.

### run_report_v2
Trigger Magrathea reports via Pub/Sub
Usage: run_report_v2 [project] [--projects <p1,p2>] [--apis <a1,a2>] [--clients <c1,c2>] [--reports <r1,r2|all>]
                     [--start <date|days-ago>] [--end <date|days-ago>] [--granularity <g>] [--creative-flow <error|all|pending>]
                     [--collection-key <k>] [--collection-ids <i1,i2|all>]
  [project]  optional, same as --projects. Without it picks projects (fzf multi, excludes datarepository).
  --apis --clients --reports  comma lists; without them picks (fzf multi). Applied to every project.
  --start --end  YYYY-MM-DD or number of days ago. Without them asks.
  --granularity  day|week|month|year|aggregated|hour. Without it picks (fzf; fixed for apis in TRUNCATE_PERIOD).
  --creative-flow  omit to NOT run the creative flow when non-interactive.
  --collection-key  needed when the api defines several keys; --collection-ids  default asks (fzf).
Non-interactive: pass every flag above that applies (missing ones fail instead of prompting).
For each project publishes to the magrathea-queue-manager topic.

## Git

### gblame
Git blame of a chosen file
Usage: gblame
Picks the file (fzf) and shows git blame in a browsable fzf.

### git_diff
Browse commits and show each one's diff
Usage: git_diff
Lists commits from all branches (fzf); the preview shows the git diff of the selected commit.

### github_clone
Clone a VMLYR repo (wms|wppmedia-) and cd into it
Usage: github_clone
Lists VMLYR repos matching wms or wppmedia- (fzf), runs git clone over SSH and enters the folder.

### gitinspect
Repo health summary
Usage: gitinspect
Shows: authors (shortlog), top 20 files changed in the last year, top 20 files with fix/bug/broken commits,
and recent revert/hotfix/emergency/rollback commits.

### glola
Commit graph of all branches
Usage: glola
git log --graph --decorate, one line per commit, all branches.

## JavaScript

### live_server
Live reload server
Usage: live_server
Runs reload -b in the current directory. Requires: sudo npm i reload -g.

### node_install_dev
Install node dev dependencies
Usage: node_install_dev
If package.json exists: npm install -D @types/node and js-yaml.

### npm_package
Run a chosen package.json script
Usage: npm_package [--script <name>]
  --script  script name. Without it lists the scripts (fzf; the preview shows the command).
Runs npm run <script>.

### ts_install_dev
Set up a TypeScript project
Usage: ts_install_dev
If package.json exists, installs @types/node (dev) and creates tsconfig.json
(ES2020, commonjs, strict, outDir ./dist, include src). Overwrites an existing tsconfig.json.

## LLM

### cclaude
Run claude through caveman
Usage: cclaude [args]
  [args]  optional. Forwarded to 'caveman claude'.

## Tmux

### ta
Attach to an existing tmux session
Usage: ta
Picks the session (fzf) and attaches. Must be run outside a tmux session.

### ts
Create the default tmux sessions and attach to one
Usage: ts
Creates (detached) the python, bash, java and docs sessions and attaches to the chosen one (fzf).

## Tools

### cheat
Query cheat.sh
Usage: cheat <command>
  <command>  required. E.g. cheat tar

### find_methods
List functions defined in .bash files of the current directory
Usage: find_methods
Recursively searches 'function name' in .bash files from the current directory.

### give_owner_to_work
chown ~/work to the current user
Usage: give_owner_to_work
Runs sudo chown -R $USER ~/work.

### help
Function documentation
Usage: help                    list everything, grouped by section
       help <section>          list one section (dataform, gcp, git, docker, tmux, tools...)
       help <function>         detailed documentation of the function
       help <section> <function>  same, restricted to the section
Pipe:  help | rg avro | help   show the detailed docs of every filtered function
Docstring: '#:' lines above 'function name' (first line = summary; the rest = details).
Section: '#@ Name' line at the top of the file; without it the file falls into Tools.

### update_terminal
Copy configs to the terminal repo and open lazygit
Usage: update_terminal
Copies .zshrc, .bashrc, .tmux.conf, nvim, starship, requirements.txt and lazygit config to $TERMINAL (uses sudo)
and opens lazygit there. Returns to the original directory on exit.

### work_time
Create/activate the work venv
Usage: work_time
Creates ~/work/work_envs/work_env if missing and activates it when no venv is active.
Also runs automatically when functions.bash is loaded.

## WSL

### wpwd
pwd as a Windows path
Usage: wpwd
Prints \\wsl.localhost\Ubuntu\<pwd> to paste into Explorer.
