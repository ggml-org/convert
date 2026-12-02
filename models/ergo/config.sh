DISPLAY_NAME="Ergo"
DEST_REPO="Ergo-GGUF"
DEP_PRIMARY="Amazon-FMR/Ergo"
# skip the pipeline's 626 GB download: convert.sh reads the weights with --remote.
# PATH_PRIMARY must exist (the pipeline validates PATH_* from the environment, not from config.sh).
PATH_PRIMARY="/tmp"
