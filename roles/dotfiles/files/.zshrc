# ~/.zshrc  -- Kali Linux のデフォルト zshrc を Arch Linux 向けに調整したもの
#
# 必要なパッケージ:
#   sudo pacman -S zsh zsh-completions zsh-syntax-highlighting zsh-autosuggestions pkgfile
#   sudo pkgfile --update                      # command-not-found 用DB
#   sudo systemctl enable --now pkgfile-update.timer   # DBの定期更新(任意)

setopt autocd              # ディレクトリ名だけで cd
#setopt correct            # コマンドのスペル訂正
setopt interactivecomments # 対話シェルでも # コメントを許可
setopt magicequalsubst     # key=value の value 部分もファイル名展開
setopt nonomatch           # マッチしないグロブでエラーにしない
setopt notify              # バックグラウンドジョブの状態を即時通知
setopt numericglobsort     # 数値を含むファイル名を数値順に
setopt promptsubst         # プロンプト内でコマンド置換を有効化

WORDCHARS=${WORDCHARS//\/} # / を単語区切りにする

# 行末に改行がない出力のあとに出る % マークを消す
PROMPT_EOL_MARK=""

# ---------------------------------------------------------------
# キーバインド
# ---------------------------------------------------------------
bindkey -e                                        # emacs キーバインド
bindkey ' ' magic-space                           # スペースで履歴展開
bindkey '^U' backward-kill-line                   # Ctrl+U
bindkey '^[[3;5~' kill-word                       # Ctrl+Delete
bindkey '^[[3~' delete-char                       # Delete
bindkey '^[[1;5C' forward-word                    # Ctrl+→
bindkey '^[[1;5D' backward-word                   # Ctrl+←
bindkey '^[[5~' beginning-of-buffer-or-history    # PageUp
bindkey '^[[6~' end-of-buffer-or-history          # PageDown
bindkey '^[[H' beginning-of-line                  # Home
bindkey '^[[F' end-of-line                        # End
bindkey '^[[Z' undo                               # Shift+Tab

# ---------------------------------------------------------------
# 補完
# ---------------------------------------------------------------
# zsh-completions(pacman)は /usr/share/zsh/site-functions に入るので fpath 追加は不要
autoload -Uz compinit
compinit -d ~/.cache/zcompdump
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' completer _expand _complete
zstyle ':completion:*' format 'Completing %d'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' list-colors ''
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' rehash true
zstyle ':completion:*' select-prompt %SScrolling active: current selection at %p%s
zstyle ':completion:*' use-compctl false
zstyle ':completion:*' verbose true
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'

# ---------------------------------------------------------------
# 履歴
# ---------------------------------------------------------------
HISTFILE=~/.zsh_history
HISTSIZE=1000
SAVEHIST=2000
setopt hist_expire_dups_first # 上限を超えたら重複から削除
setopt hist_ignore_dups       # 直前と同じコマンドは記録しない
setopt hist_ignore_space      # 先頭がスペースのコマンドは記録しない
setopt hist_verify            # 履歴展開したら実行前に確認
#setopt share_history         # 端末間で履歴を共有

# history で全履歴を表示
alias history="history 0"

# time コマンドの出力形式
TIMEFMT=$'\nreal\t%E\nuser\t%U\nsys\t%S\ncpu\t%P'

# ---------------------------------------------------------------
# プロンプト
# ---------------------------------------------------------------
# カラー対応端末か判定
case "$TERM" in
    xterm-color|*-256color|xterm-kitty|alacritty|foot*|wezterm|xterm-ghostty) color_prompt=yes;;
esac

# 色を強制する場合はコメントを外す
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
        color_prompt=yes
    else
        color_prompt=
    fi
fi

configure_prompt() {
    prompt_symbol=㉿
    # root のときは髑髏にする場合はコメントを外す
    #[ "$EUID" -eq 0 ] && prompt_symbol=💀
    case "$PROMPT_ALTERNATIVE" in
        twoline)
            PROMPT=$'%F{%(#.blue.green)}┌──${VIRTUAL_ENV:+($(basename $VIRTUAL_ENV))─}(%B%F{%(#.red.blue)}%n'$prompt_symbol$'%m%b%F{%(#.blue.green)})-[%B%F{reset}%(6~.%-1~/…/%4~.%5~)%b%F{%(#.blue.green)}]\n└─%B%(#.%F{red}#.%F{blue}$)%b%F{reset} '
            # 右プロンプトに終了コードとジョブ数を出す場合はコメントを外す
            #RPROMPT=$'%(?.. %? %F{red}%B⨯%b%F{reset})%(1j. %j %F{yellow}%B⚙%b%F{reset}.)'
            ;;
        oneline)
            PROMPT=$'${VIRTUAL_ENV:+($(basename $VIRTUAL_ENV))}%B%F{%(#.red.blue)}%n@%m%b%F{reset}:%B%F{%(#.blue.green)}%~%b%F{reset}%(#.#.$) '
            RPROMPT=
            ;;
        backtrack)
            PROMPT=$'${VIRTUAL_ENV:+($(basename $VIRTUAL_ENV))}%B%F{red}%n@%m%b%F{reset}:%B%F{blue}%~%b%F{reset}%(#.#.$) '
            RPROMPT=
            ;;
    esac
    unset prompt_symbol
}

# プロンプトの種類: twoline / oneline / backtrack
PROMPT_ALTERNATIVE=twoline
NEWLINE_BEFORE_PROMPT=yes

if [ "$color_prompt" = yes ]; then
    # Python venv の (venv) 表示は自前で出すので無効化
    VIRTUAL_ENV_DISABLE_PROMPT=1

    configure_prompt

    # zsh-syntax-highlighting(Arch のパス)
    if [ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
        . /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
        ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern)
        ZSH_HIGHLIGHT_STYLES[default]=none
        ZSH_HIGHLIGHT_STYLES[unknown-token]=underline
        ZSH_HIGHLIGHT_STYLES[reserved-word]=fg=cyan,bold
        ZSH_HIGHLIGHT_STYLES[suffix-alias]=fg=green,underline
        ZSH_HIGHLIGHT_STYLES[global-alias]=fg=green,bold
        ZSH_HIGHLIGHT_STYLES[precommand]=fg=green,underline
        ZSH_HIGHLIGHT_STYLES[commandseparator]=fg=blue,bold
        ZSH_HIGHLIGHT_STYLES[autodirectory]=fg=green,underline
        ZSH_HIGHLIGHT_STYLES[path]=bold
        ZSH_HIGHLIGHT_STYLES[path_pathseparator]=
        ZSH_HIGHLIGHT_STYLES[path_prefix_pathseparator]=
        ZSH_HIGHLIGHT_STYLES[globbing]=fg=blue,bold
        ZSH_HIGHLIGHT_STYLES[history-expansion]=fg=blue,bold
        ZSH_HIGHLIGHT_STYLES[command-substitution]=none
        ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]=fg=magenta,bold
        ZSH_HIGHLIGHT_STYLES[process-substitution]=none
        ZSH_HIGHLIGHT_STYLES[process-substitution-delimiter]=fg=magenta,bold
        ZSH_HIGHLIGHT_STYLES[single-hyphen-option]=fg=green
        ZSH_HIGHLIGHT_STYLES[double-hyphen-option]=fg=green
        ZSH_HIGHLIGHT_STYLES[back-quoted-argument]=none
        ZSH_HIGHLIGHT_STYLES[back-quoted-argument-delimiter]=fg=blue,bold
        ZSH_HIGHLIGHT_STYLES[single-quoted-argument]=fg=yellow
        ZSH_HIGHLIGHT_STYLES[double-quoted-argument]=fg=yellow
        ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]=fg=yellow
        ZSH_HIGHLIGHT_STYLES[rc-quote]=fg=magenta
        ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]=fg=magenta,bold
        ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]=fg=magenta,bold
        ZSH_HIGHLIGHT_STYLES[back-dollar-quoted-argument]=fg=magenta,bold
        ZSH_HIGHLIGHT_STYLES[assign]=none
        ZSH_HIGHLIGHT_STYLES[redirection]=fg=blue,bold
        ZSH_HIGHLIGHT_STYLES[comment]=fg=black,bold
        ZSH_HIGHLIGHT_STYLES[named-fd]=none
        ZSH_HIGHLIGHT_STYLES[numeric-fd]=none
        ZSH_HIGHLIGHT_STYLES[arg0]=fg=cyan
        ZSH_HIGHLIGHT_STYLES[bracket-error]=fg=red,bold
        ZSH_HIGHLIGHT_STYLES[bracket-level-1]=fg=blue,bold
        ZSH_HIGHLIGHT_STYLES[bracket-level-2]=fg=green,bold
        ZSH_HIGHLIGHT_STYLES[bracket-level-3]=fg=magenta,bold
        ZSH_HIGHLIGHT_STYLES[bracket-level-4]=fg=yellow,bold
        ZSH_HIGHLIGHT_STYLES[bracket-level-5]=fg=cyan,bold
        ZSH_HIGHLIGHT_STYLES[cursor-matchingbracket]=standout
    fi
else
    PROMPT='%n@%m:%~%(#.#.$) '
fi
unset color_prompt force_color_prompt

# Ctrl+P で 1行 / 2行プロンプトを切り替え
toggle_oneline_prompt(){
    if [ "$PROMPT_ALTERNATIVE" = oneline ]; then
        PROMPT_ALTERNATIVE=twoline
    else
        PROMPT_ALTERNATIVE=oneline
    fi
    configure_prompt
    zle reset-prompt
}
zle -N toggle_oneline_prompt
bindkey ^P toggle_oneline_prompt

# 端末のタイトルを user@host:dir にする
case "$TERM" in
xterm*|rxvt*|Eterm|aterm|kterm|gnome*|alacritty|foot*|wezterm)
    TERM_TITLE=$'\e]0;%n@%m: %~\a'
    ;;
*)
    ;;
esac

precmd() {
    # 端末タイトル
    print -Pnr -- "$TERM_TITLE"

    # プロンプトの前に空行を入れる(初回は除く)
    if [ "$NEWLINE_BEFORE_PROMPT" = yes ]; then
        if [ -z "$_NEW_LINE_BEFORE_PROMPT" ]; then
            _NEW_LINE_BEFORE_PROMPT=1
        else
            print ""
        fi
    fi
}

# ---------------------------------------------------------------
# 色・エイリアス
# ---------------------------------------------------------------
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    export LS_COLORS="$LS_COLORS:ow=30;44:" # other-writable ディレクトリの色を見やすく

    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='grep -F --color=auto'   # fgrep/egrep は非推奨なので grep -F / -E で代替
    alias egrep='grep -E --color=auto'
    alias diff='diff --color=auto'
    alias ip='ip --color=auto'

    # less / man の色
    export LESS_TERMCAP_mb=$'\E[1;31m'     # 点滅開始
    export LESS_TERMCAP_md=$'\E[1;36m'     # 太字開始
    export LESS_TERMCAP_me=$'\E[0m'        # 太字/点滅終了
    export LESS_TERMCAP_so=$'\E[01;33m'    # 反転開始
    export LESS_TERMCAP_se=$'\E[0m'        # 反転終了
    export LESS_TERMCAP_us=$'\E[1;32m'     # 下線開始
    export LESS_TERMCAP_ue=$'\E[0m'        # 下線終了

    # 補完候補にも ls と同じ色を付ける
    zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
    zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
fi

alias ll='ls -l'
alias la='ls -A'
alias l='ls -CF'

# ---------------------------------------------------------------
# プラグイン
# ---------------------------------------------------------------
# zsh-autosuggestions(Arch のパス)
if [ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
    . /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
    # 候補の色を変える
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#999'
fi

# command-not-found(Arch は pkgfile が提供)
if [ -f /usr/share/doc/pkgfile/command-not-found.zsh ]; then
    . /usr/share/doc/pkgfile/command-not-found.zsh
fi
