#@ GCP
#This file contains all the functions that are used to interact with GCP and magrathea enviroment

GCP_REGIONS=(
"southamerica-west1"
"asia-northeast1"
"me-central2"
"us-south1"
"us-east5"
"asia-southeast2"
"us-east1"
"southamerica-east1"
"europe-west1"
"europe-central2"
"europe-west10"
"europe-southwest1"
"asia-south1"
"us-east4"
"europe-west8"
"asia-southeast1"
"europe-west2"
"us-west3"
"europe-west3"
"asia-northeast2"
"northamerica-south1"
"australia-southeast2"
"europe-west9"
"europe-west6"
"me-central1"
"africa-south1"
"me-west1"
"northamerica-northeast2"
"europe-north2"
"asia-northeast3"
"europe-west12"
"asia-east2"
"asia-east1"
"australia-southeast1"
"us-west2"
"northamerica-northeast1"
"europe-north1"
"asia-south2"
"us-west4"
"us-west1"
"us-central1"
"europe-west4"
  )


#: Run Cloud Build triggers across projects
#: Usage: cloudbuild_republish [branch] [--branch <b>] [--projects <p1,p2>] [--triggers <t1,t2>]
#:   [branch]    optional, default main (same as --branch).
#:   --projects  comma list. Without it picks projects (fzf multi).
#:   --triggers  comma list. Without it picks triggers on the first project (fzf multi).
#: Non-interactive: pass --projects and --triggers (no TTY and missing flag = error).
#: Runs the same triggers in every project. Region us-central1 (southamerica-east1 for tegrainc projects).
function cloudbuild_republish {
  _cloudbuild_run 0 "$@"
}

#: Run Cloud Build triggers with _FORCE_BUILD=true
#: Usage: cloudbuild_publish_new [branch] [--branch <b>] [--projects <p1,p2>] [--triggers <t1,t2>]
#: Same flags as cloudbuild_republish, but passes --substitutions=_FORCE_BUILD=true. Does not work for tegra projects.
function cloudbuild_publish_new {
  _cloudbuild_run 1 "$@"
}

# private: _cloudbuild_run <force 0|1> [args of cloudbuild_republish]
function _cloudbuild_run {
  local force=$1; shift
  local -A o; zparseopts -D -E -A o -- -branch: -projects: -triggers:
  local BRANCH=${o[--branch]#=}; BRANCH=${BRANCH:-${1:-main}}
  local projects=(${(s:,:)${o[--projects]#=}}) triggers=(${(s:,:)${o[--triggers]#=}}) PROJECT_ID REGION t subs=()
  (( force )) && subs=(--substitutions="_FORCE_BUILD=true")
  (( $#projects )) || projects=(${(f)"$(gcloud projects list --format='value(projectId)' | _fzf --tmux -m)"})
  (( $#projects )) || { echo "missing --projects" >&2; return 1; }
  echo "Publishing on branch ${BRANCH}"

  for PROJECT_ID in $projects; do
    REGION="us-central1"
    if (( force )); then
      [[ $PROJECT_ID == *tegra* ]] && { echo "PROJETO DE TEGRA NA DA PRA USAR O BUILD AINDA!" >&2; return 1; }
    else
      [[ $PROJECT_ID == *tegrainc* ]] && REGION="southamerica-east1"
    fi

    if (( ! $#triggers )); then
      triggers=(${(f)"$(gcloud builds triggers list --region="$REGION" --project "$PROJECT_ID" --format='value(name)' | _fzf --tmux -m)"})
      (( $#triggers )) || { echo "missing --triggers" >&2; return 1; }
    fi

    for t in $triggers; do
      echo "${t} --> ${PROJECT_ID}"
      gcloud builds triggers run "$t" --branch="$BRANCH" --project="$PROJECT_ID" --region="$REGION" "${subs[@]}" 1>/dev/null
    done
  done
}



#: Authenticated POST to a Cloud Function with saved payloads
#: Usage: gcp_curl_post [-n <file>] [-r <region>] [-s] [--project <p>] [--region <r>] [--url <url>] [--payload <f1,f2>] [--no-edit]
#:   -n <file>    opens ~/.payloads/<file> in nvim (create/edit a payload)
#:   -r <region>  region (default us-central1; same as --region)
#:   -s           picks the body of a Cloud Scheduler POST job (fzf, preview decodes base64 to json)
#:   --project    project id. Without it picks (fzf).
#:   --url        function URL. Without it picks (fzf).
#:   --payload    comma list of files in ~/.payloads (or absolute paths). Without it picks (fzf multi).
#:   --no-edit    do not open nvim on each payload (never opens it without a TTY).
#: Non-interactive: --project --url --payload. POSTs each payload with an identity token.
function gcp_curl_post {

    local -A o; zparseopts -D -E -A o -- -project: -region: -url: -payload: -no-edit
    local REGION=${o[--region]#=}; REGION=${REGION:-us-central1}
    local PROJECT=${o[--project]#=}
    PROJECT=${PROJECT:-$(gcloud projects list --format="value(projectId)" | _fzf --tmux 90% --prompt="Selecione o Projeto> ")}
    [[ -n $PROJECT ]] || { echo "missing --project" >&2; return 1; }
    local PAYLOAD_PATH="$HOME/.payloads" OPTIND=1 flag SCHEDULER PAYLOAD URL PAYLOAD_FILE files=()
    mkdir -p "${PAYLOAD_PATH}"
    while getopts "s:n:r:" flag;
    do
        case "${flag}" in
          n)
            nvim "${PAYLOAD_PATH}/${OPTARG}"
            ;;
          r)
            REGION="${OPTARG}"
            ;;
          s)

            SCHEDULER=$(gcloud scheduler jobs list --project $PROJECT --format=json --filter="httpTarget.httpMethod:POST" --location=$REGION | jq -r '.[].httpTarget.body' 2>/dev/null)
            PAYLOAD=$(echo "${SCHEDULER}" | fzf --tmux 90%  --preview="echo {} | base64 -d | jq -C")
            echo "${PAYLOAD}" | base64 -d | jq > "${PAYLOAD_PATH}/${OPTARG}"
            nvim "${PAYLOAD_PATH}/${OPTARG}"

            ;;
          *)
            echo "-n <FILE NAME>  (will create a new empty file)"
            echo "-s <FILE NAME> (will check scheduler of the project for a payload)"
            return 1
            ;;
        esac
    done

    URL=${o[--url]#=}
    URL=${URL:-$(gcloud functions list --project $PROJECT --format="value(url)" | _fzf --tmux 90%)}
    [[ -n $URL ]] || { echo "missing --url" >&2; return 1; }

    if [[ -n ${o[--payload]} ]]; then
      local f; for f in ${(s:,:)${o[--payload]#=}}; do [[ $f == /* ]] || f="${PAYLOAD_PATH}/${f}"; files+=("$f"); done
    else
      files=(${(f)"$(find $PAYLOAD_PATH -type f | _fzf --tmux 90% -m --preview="batcat --color always {}" --prompt="Selecione o payload> ")"})
    fi
    (( $#files )) || { echo "missing --payload" >&2; return 1; }

    for PAYLOAD_FILE in $files;
    do
      (( ! ${+o[--no-edit]} )) && [[ -t 2 ]] && nvim $PAYLOAD_FILE
      PAYLOAD=$(cat $PAYLOAD_FILE)
      echo $PAYLOAD | jq
      curl -X POST "$URL" \
      -H "Authorization: bearer $(gcloud auth print-identity-token)" \
      -H "Content-Type: application/json" \
      -d "${PAYLOAD}"

    done

}

#: ADC login impersonating a service account
#: Usage: gcp_impersonate [--projects <p1,p2>] [--sa <email>]
#:   --projects  comma list. Without it picks (fzf).
#:   --sa        service account email (used for every project). Without it picks per project (fzf).
#: Runs gcloud auth application-default login --impersonate-service-account.
function gcp_impersonate {

        local -A o; zparseopts -D -E -A o -- -projects: -sa:
        local projects=(${(s:,:)${o[--projects]#=}}) PROJECT SA=${o[--sa]#=}
        (( $#projects )) || projects=(${(f)"$(gcloud projects list --format='value(projectId)' | _fzf --tmux)"})
        (( $#projects )) || { echo "missing --projects" >&2; return 1; }
        for PROJECT in $projects;
        do
            local sa=${SA:-$(gcloud iam service-accounts list --project="${PROJECT}" --format="value(email)" | _fzf --tmux)}
            [[ -n $sa ]] || { echo "missing --sa" >&2; return 1; }
            gcloud auth application-default login --impersonate-service-account="${sa}"
        done
}


#: Activate a service account from a key JSON
#: Usage: gcp_sa_sheets_credentials <file.json>
#:   <file.json>  required. SA key, relative to the current directory.
#: Revokes current auth and ADC and activates the SA (client_email from the JSON).
function gcp_sa_sheets_credentials {
  FILE=$1
  CURRENT_DIR=$(pwd)
  gcloud auth revoke
  gcloud auth application-default revoke
  gcloud auth activate-service-account  $( cat "${CURRENT_DIR}/${FILE}" | jq -r '.client_email' ) --key-file="${CURRENT_DIR}/${FILE}"
}

#: Add IAM roles to users/SAs across projects
#: Usage: iam_add [-u] [--projects <p1,p2>] [--roles <r1,r2>] [--users <u1,u2>] [--sa <u1,u2>]
#:   -u          clears and rebuilds the roles cache (gcp_roles.json)
#:   --projects  comma list. Without it picks (fzf multi).
#:   --roles     comma list of role names (roles/viewer,...). Without it picks (fzf multi).
#:   --users     comma list of emails. Without it asks (read).
#:   --sa        comma list of the --users that are service accounts. Without a TTY, others are users.
#: Emails matching wppmediaservices|cherry|fbiz|wppmedia|wppcommerce are always users.
#: Non-interactive: --projects --roles --users [--sa].
function iam_add {

    local -A o; zparseopts -D -E -A o -- u -projects: -roles: -users: -sa:
    local CACHE="${HOME}/terminal/terminal_functions/gcp_roles.json"
    local PROJECTS=(${(s:,:)${o[--projects]#=}}) ROLES=(${(s:,:)${o[--roles]#=}}) GCP_USERS=(${(s:,:)${o[--users]#=}}) SA_LIST=(${(s:,:)${o[--sa]#=}})
    local PRINT_ROLE USER_EMAIL IS_SA ORIGINAL_EMAIL PROJECT_ID ROLE selected

    if (( ${+o[-u]} ));
    then
      echo "Clearing Roles Cache..."
      rm -f "${CACHE}"
    fi

    (( $#PROJECTS )) || PROJECTS=(${(f)"$(gcloud projects list --format='value(PROJECT_ID)' | _fzf --tmux 90% -m --prompt='Projetos> ')"})
    (( $#PROJECTS )) || { echo "missing --projects" >&2; return 1; }

    if (( ! $#ROLES )); then
      if [ ! -e "${CACHE}" ];
      then
        echo "Populating GCP Roles...."
        gcloud iam roles list --format=json | jq -c '.[]'  >> "${CACHE}"
        echo "Populating GCP Organization Roles...."
        gcloud iam roles list --organization 239620507249 --format=json | jq -c '.[]'  >> "${CACHE}"
      fi
      selected=$(jq -r '. | .title +" >" + .name ' "${CACHE}" | \
      _fzf -m --tmux 90% --prompt='Roles> ' \
      --preview-window=bottom:15% \
        --preview "selected_name=\$(echo {} | cut -d '>' -f 2); \
                  jq -r --arg name \"\$selected_name\" 'select(.name == \$name) | .description' ${CACHE}"
                )
      ROLES=($(echo $selected | cut -d '>' -f 2))
    fi
    (( $#ROLES )) || { echo "missing --roles" >&2; return 1; }

    echo "Roles to add..."
    for PRINT_ROLE in "${ROLES[@]}";
    do
      echo "✨ ${PRINT_ROLE}"
    done

    if (( ! $#GCP_USERS )); then
      [[ -t 0 ]] || { echo "missing --users" >&2; return 1; }
      echo -n "Insira a lista de usuarios separado por espaço "
      read selected
      GCP_USERS=(${=selected})
    fi

    for USER_EMAIL in "${GCP_USERS[@]}";
    do
        IS_SA="n"

        if echo "${USER_EMAIL}" | grep -qE "wppmediaservices|cherry|fbiz|wppmedia|wppcommerce";
        then
          echo "$USER_EMAIL is a user"
        elif (( ${SA_LIST[(Ie)$USER_EMAIL]} )); then
          IS_SA="y"
        elif [[ -t 0 && $#SA_LIST -eq 0 ]]; then
          echo -n "is SA [$USER_EMAIL] ? [Y/N] "
          read IS_SA
        fi

        ORIGINAL_EMAIL="${USER_EMAIL}"

        if [[ $IS_SA = "Y" || $IS_SA = "y" ]];
        then
          USER_EMAIL="serviceAccount:${USER_EMAIL}"
        else
          USER_EMAIL="user:${USER_EMAIL}"
        fi

        for PROJECT_ID in $PROJECTS;
        do
          echo ""
          echo "---------------- [$PROJECT_ID] -----------------"
          for ROLE in $ROLES;
          do

            gcloud projects add-iam-policy-binding $PROJECT_ID --member="${USER_EMAIL}" --role=$ROLE -q --condition=None &>/dev/null

            if [ $? -eq 0 ]; then
              echo "Usuario [$ORIGINAL_EMAIL] adicionado [$ROLE] 🌞"
            else
              echo "Erro [$ORIGINAL_EMAIL] para role [$ROLE] 🚩"
            fi

          done
        done

    done

}


#: Decode an AppsFlyer report URL
#: Usage: appsflyer_url "<url>"
#:   "<url>"  required, in double quotes (because of &). -h shows the script help.
function appsflyer_url {


  current_dir=$(pwd)
  cd $HOME/terminal/terminal_python/appsflyer

  result=$(python parse_report.py $@)

  if [[ $? == 0 ]]; then
    echo $result | jq
  else
    echo $result
  fi

  cd $current_dir


}


#: SSH into a Compute Engine VM
#: Usage: gce_connect [--project <p>] [--instance <name>] [--command <cmd>]
#:   --project   without it picks (fzf).
#:   --instance  without it picks a RUNNING instance (fzf).
#:   --command   runs the command over ssh and exits (non-interactive).
function gce_connect {

    local -A o; zparseopts -D -E -A o -- -project: -instance: -command:
    local project=${o[--project]#=} instance=${o[--instance]#=} cmd=${o[--command]#=}
    project=${project:-$(gcloud projects list --format="value(projectId)" | _fzf --tmux 90%)}
    [[ -n $project ]] || { echo "missing --project" >&2; return 1; }
    instance=${instance:-$(gcloud compute instances list --project=$project --filter="status:RUNNING" --format="value(name)" | _fzf --tmux 90%)}
    [[ -n $instance ]] || { echo "missing --instance" >&2; return 1; }
    gcloud compute ssh $instance --project $project ${cmd:+--command="$cmd"}
}

#: List Cloud Function collection ids
#: Usage: cloudfunction_collectionids [--project <p>]
#:   --project  without it picks (fzf, excludes datarepository).
#: Runs list_collectionid.py.
function cloudfunction_collectionids {

  local -A o; zparseopts -D -E -A o -- -project:
  local current_dir=$(pwd) project=${o[--project]#=} result
  project=${project:-$(gcloud projects list --format="value(projectId)" --filter="NOT projectId ~ datarepository" | _fzf --tmux 90%)}
  [[ -n $project ]] || { echo "missing --project" >&2; return 1; }

  cd $HOME/terminal/terminal_python/cloudfunction
  result=$(python list_collectionid.py $project)
  echo "${result}"
  cd $current_dir

}


#: Redo gcloud and ADC login
#: Usage: gcp_auth [project]
#:   [project]  optional. If given, runs gcloud auth login and application-default login for that project (--no-launch-browser on the first).
#: Always revokes all credentials first.
function gcp_auth {

  gcloud auth revoke --all

  if [[ "$#" != "0" ]]; then

      gcloud auth login --project $1 --no-launch-browser --enable-gdrive-access
      gcloud auth application-default login --project $1 #--no-launch-browser --scopes="https://www.googleapis.com/auth/drive,https://www.googleapis.com/auth/cloud-platform"

  else
      gcloud auth login --enable-gdrive-access
      gcloud auth application-default login #--scopes="https://www.googleapis.com/auth/drive,https://www.googleapis.com/auth/cloud-platform"
  fi

  clear
  gcloud config list

}


#: Switch the gcloud project and the ADC quota project
#: Usage: gcp_change_project <project>
#:   <project>  required. Clears the screen at the end.
function gcp_change_project {
  gcloud config set project $1 --quiet 2>/dev/null
  gcloud auth application-default set-quota-project $1 --quiet 2>/dev/null
  clear

}


#: Decrypt a file with KMS
#: Usage: kms_decrypt <file> --project=<PROJECT_ID> [-r]
#:   -r  replace the content of the original file
#:   -h  script help (decrypt.py)
function kms_decrypt {
  work_time
  current_dir=$(pwd)
  cd $HOME/terminal/terminal_python/kms_script

  for i in "$@" ; do
    if [[ $i == "-h" ]] ; then
        python3 decrypt.py -h
        break
    fi
  done

  result=$(python3 decrypt.py $@)
  cd $current_dir

}


#: Encrypt a file with KMS
#: Usage: kms_encrypt <file> --project=<PROJECT_ID> [-r]
#:   -r  replace the content of the original file
#:   -h  script help (encrypt.py)
function kms_encrypt {
  work_time
  current_dir=$(pwd)
  cd $HOME/terminal/terminal_python/kms_script

  for i in "$@" ; do
    if [[ $i == "-h" ]] ; then
        python3 decrypt.py -h
        break
    fi
  done

  python3 encrypt.py $@
  cd $current_dir

}


#: Send a JSON file as a Firestore document
#: Usage: firestore_send_document <firestore_path> [--file <f>] [--project <p>]
#:   <firestore_path>  required. E.g. collection/document
#:   --file     JSON file (relative to the current directory or absolute). Without it picks (fzf).
#:   --project  without it picks (fzf).
#: Runs send_document.py.
function firestore_send_document {
  work_time
  local -A o; zparseopts -D -E -A o -- -file: -project:
  local current_dir=$(pwd) FNAME=${o[--file]#=} PROJECT=${o[--project]#=} result
  FNAME=${FNAME:-$(_fzf --tmux)}
  [[ -n $FNAME ]] || { echo "missing --file" >&2; return 1; }
  [[ $FNAME == /* ]] || FNAME="$(pwd)/${FNAME}"
  PROJECT=${PROJECT:-$(gcloud projects list --format="value(projectId)" | _fzf --tmux)}
  [[ -n $PROJECT ]] || { echo "missing --project" >&2; return 1; }

  cd $HOME/terminal/terminal_python/firestore_script
  result=$(python3 send_document.py $1 --project="${PROJECT}" --file="${FNAME}")

  last_execution=$?

  if [[ $last_execution -eq 0 && $(echo $result) =~ "\{" ]]; then
      echo $result | jq
  else

    echo $result

  fi;

  cd $current_dir

}


#: Download a decrypted Firestore document into cred.json
#: Usage: credentials_get_document <firestore_path> --project=<PROJECT_ID>
#: Runs firestore_get_document with -d, writes cred.json and adds cred.json to .gitignore.
function credentials_get_document {
  work_time
  current_dir=$(pwd)

  firestore_get_document $@ -d > cred.json
  echo -e "\ncred.json" >> ".gitignore"


}



#: Read a Firestore document
#: Usage: firestore_get_document <firestore_path> --project=<PROJECT_ID> [-d]
#:   -d  decrypt the content
#:   -h  script help (getDocument.py)
function firestore_get_document {
  work_time
  current_dir=$(pwd)
  cd $HOME/terminal/terminal_python/firestore_script
  result=$(python3 getDocument.py $@)

  last_execution=$?

  if [[ $last_execution -eq 0 && $(echo $result) =~ "\{" ]]; then
      echo $result
  else

    echo $result

  fi;

  cd $current_dir



}

#: Trigger Magrathea reports via Pub/Sub
#: Usage: run_report_v2 [project] [--projects <p1,p2>] [--apis <a1,a2>] [--clients <c1,c2>] [--reports <r1,r2|all>]
#:                      [--start <date|days-ago>] [--end <date|days-ago>] [--granularity <g>] [--creative-flow <error|all|pending>]
#:                      [--collection-key <k>] [--collection-ids <i1,i2|all>]
#:   [project]  optional, same as --projects. Without it picks projects (fzf multi, excludes datarepository).
#:   --apis --clients --reports  comma lists; without them picks (fzf multi). Applied to every project.
#:   --start --end  YYYY-MM-DD or number of days ago. Without them asks.
#:   --granularity  day|week|month|year|aggregated|hour. Without it picks (fzf; fixed for apis in TRUNCATE_PERIOD).
#:   --creative-flow  omit to NOT run the creative flow when non-interactive.
#:   --collection-key  needed when the api defines several keys; --collection-ids  default asks (fzf).
#: Non-interactive: pass every flag above that applies (missing ones fail instead of prompting).
#: For each project publishes to the magrathea-queue-manager topic.
function run_report_v2 {

  local -A o; zparseopts -D -E -A o -- -projects: -apis: -clients: -reports: -start: -end: -granularity: -creative-flow: -collection-key: -collection-ids:
  local current_dir=$(pwd) PROJECTS=(${(s:,:)${o[--projects]#=}}) APIS CLIENTS REPORTS PROJECT_ID API CLIENT PAYLOAD_FILE
  cd $HOME/terminal/terminal_python

  [[ -n $1 ]] && PROJECTS=($1)
  (( $#PROJECTS )) || PROJECTS=(${(f)"$(gcloud projects list --format='value(projectId)' --filter='NOT projectId ~ datarepository' | _fzf --tmux 90% -m --prompt='Project> ')"})
  (( $#PROJECTS )) || { echo "missing --projects" >&2; cd "${current_dir}"; return 1; }

  [[ -n ${o[--start]} ]] && export RR_START=${o[--start]#=}
  [[ -n ${o[--end]} ]] && export RR_END=${o[--end]#=}
  [[ -n ${o[--granularity]} ]] && export RR_GRANULARITY=${o[--granularity]#=}
  [[ -n ${o[--creative-flow]} ]] && export RR_CREATIVE_FLOW=${o[--creative-flow]#=}
  [[ -n ${o[--collection-key]} ]] && export RR_COLLECTION_KEY=${o[--collection-key]#=}
  [[ -n ${o[--collection-ids]} ]] && export RR_COLLECTION_IDS=${o[--collection-ids]#=}
  [[ -t 2 ]] || export RR_NONINTERACTIVE=1

  for PROJECT_ID in "${PROJECTS[@]}";
  do
    APIS=(${(s:,:)${o[--apis]#=}})
    (( $#APIS )) || APIS=(${(f)"$(python $HOME/terminal/terminal_python/firestore_script/search_apis.py "${PROJECT_ID}" | _fzf --tmux -m --prompt="APIs for project [${PROJECT_ID}]> ")"})
    (( $#APIS )) || { echo "missing --apis" >&2; cd "${current_dir}"; return 1; }
    for API in $APIS;
    do
      CLIENTS=(${(s:,:)${o[--clients]#=}})
      (( $#CLIENTS )) || CLIENTS=(${(f)"$(python "${HOME}/terminal/terminal_python/firestore_script/search_clients.py" "${PROJECT_ID}" | _fzf --tmux -m --prompt="Clients for project [${PROJECT_ID}]> ")"})
      (( $#CLIENTS )) || { echo "missing --clients" >&2; cd "${current_dir}"; return 1; }
      for CLIENT in $CLIENTS;
      do

        REPORTS=(${(s:,:)${o[--reports]#=}})
        (( $#REPORTS )) || REPORTS=(${(f)"$(python "${HOME}/terminal/terminal_python/firestore_script/search_report.py" "${PROJECT_ID}" "${CLIENT}" "${API}" | _fzf --tmux -m --prompt="[${PROJECT_ID}] Reports for [${CLIENT} - ${API}]> ")"})
        (( $#REPORTS )) || { echo "missing --reports" >&2; cd "${current_dir}"; return 1; }
        python $HOME/terminal/terminal_python/run_report_v2.py "${PROJECT_ID}" "${CLIENT}" "${API}" "${(j:,:)REPORTS}"
      done


    done

      for PAYLOAD_FILE in /tmp/run_report_v2*.json(N);
      do
        gcloud pubsub topics publish magrathea-queue-manager --project=$PROJECT_ID  --message="$(cat "${PAYLOAD_FILE}" | jq -c)"
        jq '.' "${PAYLOAD_FILE}"
        rm "${PAYLOAD_FILE}"
      done

  done

  unset RR_START RR_END RR_GRANULARITY RR_CREATIVE_FLOW RR_COLLECTION_KEY RR_COLLECTION_IDS RR_NONINTERACTIVE
  cd "${current_dir}"

}



#: Trigger a Magrathea report via run_report.py
#: Usage: run_report [project] [--project <p>]
#:   [project]  optional. Without it, picks the project (fzf, excludes datarepository).
#: INTERACTIVE ONLY (run_report.py asks dates/report/collection). For automation use run_report_v2 with flags.
#: Generates report_tmp.json and publishes to the magrathea-queue-manager topic.
function run_report {
  work_time
  local -A o; zparseopts -D -E -A o -- -project:
  local current_dir=$(pwd) project
  project=${o[--project]#=}; project=${project:-$1}
  [[ -t 2 ]] || { echo "run_report is interactive only; use run_report_v2 with flags" >&2; return 1; }
  cd $HOME/terminal/terminal_python

  project=${project:-$(gcloud projects list --format="value(projectId)" --filter="NOT projectId ~ datarepository" | fzf --tmux 90% )}
  python run_report.py $project

  pubsub_payload=$(cat report_tmp.json)

  if [[ $? == 0 || $? -eq "0" ]];then

    echo $project
    echo $pubsub_payload

    gcloud pubsub topics publish magrathea-queue-manager --project=$project  --message="$(cat report_tmp.json | jq -c)"
    rm report_tmp.json

  fi

  cd $current_dir

}




#: Export the env vars of a Cloud Function
#: Usage: gcp_function_copy_envs [--project <p>] [--function <name>] [--region <r>]
#:   Without a flag, picks it (fzf). Writes the variables to gcp_env.json in the current directory
#:   and copies a python loader snippet to the clipboard.
function gcp_function_copy_envs {

  local -A o; zparseopts -D -E -A o -- -project: -function: -region:
  local project_id=${o[--project]#=} function_name=${o[--function]#=} selected_region=${o[--region]#=}
  project_id=${project_id:-$(gcloud projects list --format="value(projectId)" | _fzf --tmux)}
  [[ -n $project_id ]] || { echo "missing --project" >&2; return 1; }
  function_name=${function_name:-$(gcloud functions list --format="value(name)" --project "${project_id}" | _fzf --tmux)}
  [[ -n $function_name ]] || { echo "missing --function" >&2; return 1; }
  function_name=${function_name//-/_}
  selected_region=${selected_region:-$(printf "%s\n" "${GCP_REGIONS[@]}" | _fzf)}
  [[ -n $selected_region ]] || { echo "missing --region" >&2; return 1; }
  gcloud functions describe "${function_name}" --project="${project_id}" --format=json  --region="${selected_region}" | jq  ".serviceConfig.environmentVariables" > gcp_env.json

  echo '''
import os
import json

with open("gcp_env.json", "r", encoding="utf-8") as fp:
    envs = json.load(fp)
for env_name,env_value in envs.items():
    os.environ[env_name]=env_value

if "LOCAL_EMULATION" in os.environ:
    del os.environ["LOCAL_EMULATION"]

  ''' | clip


}

#: magrathea_package_tester container
#: Usage: magrathea_tester
#: Configures docker for Artifact Registry and runs the magrathea_package_tester image with the current directory mounted at /app.
function magrathea_tester {
    gcloud auth configure-docker us-central1-docker.pkg.dev &>/dev/null
    docker run -v .:/app -it --rm "us-central1-docker.pkg.dev/hitchhikers-magrathea/magrathea-cicd/magrathea_package_tester:latest" /bin/bash
}




#: Clone a Firestore tree
#: Usage: firestore_clone_tree --project=<PROJECT_ID> --path=<path> [--database=<db>]
#:   --database  optional, default (default)
#:   -h          script help (clone_tree.py)
function firestore_clone_tree {
  python3 $HOME/terminal/terminal_python/firestore_script/clone_tree.py "$@"
}
