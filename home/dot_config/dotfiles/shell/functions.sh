# Shared by personal Bash and Zsh shells.
mkdird() {
    if [ "$#" -ne 1 ]; then
        printf 'Usage: mkdird DIRECTORY\n' >&2
        return 2
    fi
    mkdir -p "$1" && cd "$1"
}
