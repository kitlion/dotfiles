# Lazy-load nvm: default node goes on PATH now, nvm.sh loads on the first `nvm` call
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"

# Skip when nvm is not installed, or already loaded (e.g. from .zprofile)
if [[ -s $NVM_DIR/nvm.sh ]] && (( ! $+functions[nvm_auto] )); then
    _nvm_load() {
        unfunction nvm 2>/dev/null
        \. "$NVM_DIR/nvm.sh"
        [[ -s $NVM_DIR/bash_completion ]] && \. "$NVM_DIR/bash_completion"
    }
    nvm() { _nvm_load; nvm "$@"; }
    () {
        local v dirs
        [[ -r $NVM_DIR/alias/default ]] && v=${$(<$NVM_DIR/alias/default)#v}
        # Newest installed version matching the default alias (e.g. 22 or 22.23.2)
        [[ $v == [0-9]* ]] && dirs=($NVM_DIR/versions/node/v$v(|.*)/bin(N/nOn))
        if (( $#dirs )); then
            path=($dirs[1] ${path:#$NVM_DIR/versions/node/*})
        else
            _nvm_load # alias such as lts/* needs nvm itself to resolve
        fi
    }
fi
