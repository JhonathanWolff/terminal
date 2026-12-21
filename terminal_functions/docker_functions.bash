#@ Docker

#: Run a throwaway container from an image with bash
#: Usage: docker_run_rm_terminal <image>
#:   <image>  required. Docker image (e.g. python:3.12)
#: Runs: docker run --rm -it --entrypoint bash <image>. Container is removed on exit.
function docker_run_rm_terminal {
  docker run --rm -it --entrypoint bash $1
}

#: Open bash in a running container
#: Usage: dcc [--container <name>] [--command <cmd>]
#:   --container  without it lists running containers (fzf).
#:   --command    runs the command with docker exec (non-interactive) instead of an interactive bash.
function dcc {

    local -A o; zparseopts -D -E -A o -- -container: -command:
    local container_name=${o[--container]#=} cmd=${o[--command]#=}
    container_name=${container_name:-$(docker ps --format '{{ .Names }}' | _fzf --tmux 90%)}
    [[ -n $container_name ]] || { echo "missing --container" >&2; return 1; }
    if [[ -n $cmd ]]; then
      docker exec $container_name bash -c "$cmd"
    else
      docker exec -it $container_name bash
    fi
}
