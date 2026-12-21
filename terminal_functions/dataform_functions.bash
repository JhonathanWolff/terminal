#@ Dataform

#: Show Dataform compilation errors
#: Usage: dt_log [--region <r>] [--project <p>] [--repository <repo>] [--out <file>]
#:   Without a flag, picks it (fzf). Fetches compilationResults with errors from the API.
#:   --out  writes the JSON to <file> and prints it (no nvim). Without it opens a temp file in nvim.
function dt_log {

    local -A o; zparseopts -D -E -A o -- -region: -project: -repository: -out:
    local REGION=${o[--region]#=} PROJECT=${o[--project]#=} REPOSITORY=${o[--repository]#=} OUT=${o[--out]#=}
    REGION=${REGION:-$(printf "%s\n" "${GCP_REGIONS[@]}" | _fzf --tmux 90% --prompt="Region for Project> ")}
    [[ -n $REGION ]] || { echo "missing --region" >&2; return 1; }
    PROJECT=${PROJECT:-$(gcloud projects list --format="value(projectId)" | _fzf --tmux 90% --prompt="Project for Dataform> ")}
    [[ -n $PROJECT ]] || { echo "missing --project" >&2; return 1; }

    local BASE_URL="https://dataform.googleapis.com/v1beta1"
    local TOKEN=$(gcloud auth print-access-token)

    REPOSITORY=${REPOSITORY:-$(curl -s -H "Authorization: Bearer ${TOKEN}" "${BASE_URL}/projects/${PROJECT}/locations/${REGION}/repositories" | jq  -r ".repositories[].name" | rev | cut -d "/" -f 1 | rev | _fzf --tmux 90% --prompt="Repository> ")}
    [[ -n $REPOSITORY ]] || { echo "missing --repository" >&2; return 1; }
    local HEADER="Authorization: Bearer ${TOKEN}"
    local file=${OUT:-/tmp/dataform_erros.json}

    curl -s -H "${HEADER}" "${BASE_URL}/projects/${PROJECT}/locations/${REGION}/repositories/${REPOSITORY}/compilationResults/" | jq ".compilationResults[] | select(has(\"compilationErrors\")) | ." > "${file}"
    if [[ -n $OUT ]]; then
        cat "${file}"
    else
        nvim "${file}"
        rm "${file}"
    fi

}

#: Save the compiled Dataform queries
#: Usage: dt_querys
#: Runs dataform compile --json and writes each table to ./compiled/<table>.sql.
function dt_querys {
    dataform compile --json > compiled.json
    mkdir -p compiled

    while IFS= read -r -d '' TABLE && IFS= read -r -d '' QUERY; do

        [[ -z "$TABLE" ]] && continue
        echo "${TABLE}"

        echo "${QUERY}" > "./compiled/${TABLE}.sql"

    done < <(jq -j '.tables[] | (.target.name, "\u0000", .query, "\u0000")' compiled.json 2>/dev/null)

    rm compiled.json
}


#: Initialize a Dataform project
#: Usage: dt_init
#: Recreates node_modules, sets up .npmrc (@datasync registry + Artifact Registry auth), npm i,
#: dataform init-creds, fixes 'for (idTable in' in .sqlx files and git-ignores .df-credentials.json.
function dt_init {

    rm -rf node_modules/ package-lock.json
    echo "@datasync:registry=https://us-central1-npm.pkg.dev/hitchhikers-magrathea/datasync-nodejs-repository/" > ".npmrc"
    npx google-artifactregistry-auth --repo-config=./.npmrc --credential-config=./.npmrc
    if ! grep -q ".npmrc" ".gitignore";
    then
        echo -e "\n.npmrc" >> ".gitignore"
    fi

    npm i
    dataform init-creds
    fd .  | grep -E ".sqlx$" | xargs -I {} sed -i 's/for (idTable in groupTables)/for (const idTable in groupTables)/g' {}
    echo ".df-credentials.json" >> ".gitignore"

}



#: Prepare a Dataform project for testing in the 'test' schema
#: Usage: dt_config [--branch <name>]
#:   --branch  branch name (created as test/<name>). Without it asks (read).
#: Same setup as dt_init (npmrc, npm i, init-creds), then runs dt_rename (schema -> test),
#: creates test/<name>, compiles and commits 'Database Rename' if it compiles.
function dt_config {

    local -A o; zparseopts -D -E -A o -- -branch:
    local branch_name=${o[--branch]#=}
    if [[ -z $branch_name ]]; then
        [[ -t 0 ]] || { echo "missing --branch" >&2; return 1; }
    fi

    rm -rf node_modules/ package-lock.json
    echo "@datasync:registry=https://us-central1-npm.pkg.dev/hitchhikers-magrathea/datasync-nodejs-repository/" > ".npmrc"
    npx google-artifactregistry-auth --repo-config=./.npmrc --credential-config=./.npmrc
    if ! grep -q ".npmrc" ".gitignore";
    then
        echo -e "\n.npmrc" >> ".gitignore"
    fi

    npm i
    dataform init-creds

    dt_rename
    if [[ -z $branch_name ]]; then
        clear
        figlet -f "slant" "Dataform Tester"
        printf "%s" "Insira o nome da branch  test/"
        read branch_name
    fi


    git checkout -b "test/${branch_name}"
    dataform compile
    if [ $? -eq 0 ];then
        git add -A &>/dev/null
        git commit -m "Database Rename" &>/dev/null
    fi


}



#: Switch the schema of Dataform files to 'test'
#: Usage: dt_rename [dir]
#:   [dir]  optional, default '.'. Changes *.js, *.sqlx and *.txt files that have a config {} block:
#: replaces or adds schema:"test". Edits files in place (no backup).
function dt_rename {

    DIR="${1:-.}"
    SCHEMA_VALUE="test"

    echo "Modificando arquivos em: $DIR"
    echo "Valor do schema: $SCHEMA_VALUE"
    echo "================================"

    BACKUP=false

    find "$DIR" -type f \( -name "*.js" -o -name "*.sqlx" -o -name "*.txt" \) | while read -r file; do

    if grep -q "config[[:space:]]*{" "$file"; then
        echo "Processando: $file"

        if [ "$BACKUP" = true ]; then
            cp "$file" "${file}.bak"
        fi

        if grep -A 20 "config[[:space:]]*{" "$file" | grep -q "schema:"; then
            sed -i.tmp '/config[[:space:]]*{/,/}/ s/schema:[[:space:]]*"[^"]*"/schema:"'$SCHEMA_VALUE'"/g; s/schema:[[:space:]]*'\''[^'\'']*'\''/schema:"'$SCHEMA_VALUE'"/g' "$file"
            echo "  ✓ Schema substituído"
        else
            sed -i.tmp '/config[[:space:]]*{/a\        schema:"'$SCHEMA_VALUE'",' "$file"
            echo "  ✓ Schema adicionado"
        fi

        rm -f "${file}.tmp"
    fi
    done

    for FILE_NAME in $(rg -l "schema:" | grep "sqlx");
    do
        sed -i "s/schema:.*/schema:\"test\",/" "${FILE_NAME}"
    done

    echo "================================"


}

#: Save the compiled Dataform queries (full name)
#: Usage: dtc
#: Like dt_querys, but writes ./compiled/<project>.<schema>.<table>.sql and adds compiled/ to .gitignore.
function dtc {

    OLD_IFS=$IFS
    IFS=$'\n'

    mkdir -p compiled

    if  ! cat .gitignore | grep -q "compiled/";
    then
        echo -e "\ncompiled/" >> ".gitignore"
    fi

    dataform compile --json 2>/dev/null |  jq -c ".tables[]" |  while IFS= read -r info; do

    schema=$(printf '%s\n' "${info}" | jq -r ".target.schema")
    table_name=$(printf '%s\n' "${info}" | jq -r ".target.name")
    project=$(printf '%s\n' "${info}" | jq -r ".target.database")
    query=$(printf '%s\n' "${info}" | jq -r ".query")
    echo -e "${query}" > "./compiled/${project}.${schema}.${table_name}.sql"

    done

    IFS=$OLD_IFS


}

#: Use the local @datasync/dataform_package via npm link
#: Usage: dt_link_lib
#: Unlinks, removes node_modules/package-lock and runs npm link. Then remove the package from package.json and run npm i.
function dt_link_lib {


    npm unlink @datasync/dataform_package --no-save
    rm -rf node_modules package-lock.json
    npm link @datasync/dataform_package
    echo "Remova o pacote da depencia do package.json e rode npm i"
}


