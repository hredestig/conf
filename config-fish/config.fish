alias qe="emacs -nw -Q"
alias lh="ls -lh"
alias la="ls -lah"
alias ls="ls"
alias lesss="ls -S"
alias update-kubeconfig="aws eks update-kubeconfig --name protein-engineering-cluster-new --region us-east-1 --profile iff_aws_rnd_ml_admin-938398057556"
# set -x PIP_EXTRA_INDEX_URL http://balder.global.iff.com:3141/packages/prod/+simple
# set -x PIP_TRUSTED_HOST balder.global.iff.com
eval (direnv hook fish)
set -x JSII_SILENCE_WARNING_UNTESTED_NODE_VERSION true
set -x CLICOLOR 1
set -x LSCOLORS gxBxhxDxfxhxhxhxhxcxcx
set -x EDITOR "emacs -nw -Q"
set -gx VISUAL emacsclient
#mcfly init fish | source
