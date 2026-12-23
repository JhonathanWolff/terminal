# Carrega as funcoes do repositorio script_utils, se existirem

script_utils_dir="${WORK:-$HOME/work}/github/script_utils/terminal_scripts"
if [ -d "$script_utils_dir" ]; then
    for file in "$script_utils_dir"/*.bash; do
        source "$file"
    done
fi
unset script_utils_dir file
