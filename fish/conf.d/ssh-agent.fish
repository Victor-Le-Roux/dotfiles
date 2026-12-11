# Agent SSH du trousseau (gcr) : la clé déverrouillée sert à git et ssh dans tous les terminaux.
if not set -q SSH_AUTH_SOCK; and test -S $XDG_RUNTIME_DIR/gcr/ssh
    set -gx SSH_AUTH_SOCK $XDG_RUNTIME_DIR/gcr/ssh
end
