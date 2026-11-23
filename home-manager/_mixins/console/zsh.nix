{ pkgs, desktop, darkmode, ... }:
let
  get_xterm_export = _desktop:
    if desktop == null then ''export TERM=xterm-256color'' else '''';

  fzf_light_mode_theme = ''
    export FZF_DEFAULT_OPTS="--color=light"
  '';
  fzf_dark_mode_theme = ''
    export FZF_DEFAULT_OPTS=" \
      --color=bg+:#363a4f,bg:#24273a,spinner:#f4dbd6,hl:#ed8796 \
      --color=fg:#cad3f5,header:#ed8796,info:#c6a0f6,pointer:#f4dbd6 \
      --color=marker:#f4dbd6,fg+:#cad3f5,prompt:#c6a0f6,hl+:#ed8796"
  '';
  fzf_theme = if darkmode then fzf_dark_mode_theme else fzf_light_mode_theme;

  ls_colors_bright_mode_hack =
    if darkmode then ""
    else ''
      # ls_colors_bright_mode_hack
      export LS_COLORS='fi=00:mi=00:mh=00:ln=01;36:or=01;31:di=01;34:ow=04;01;34:st=34:tw=04;34:'
      LS_COLORS+='pi=01;33:so=01;33:do=01;33:bd=01;33:cd=01;33:su=01;35:sg=01;35:ca=01;35:ex=01;32'
      export LSCOLORS='ExGxDxDxCxDxDxFxFxexEx'
      zstyle ':completion:*' list-colors '=(#b)(--[^ ]#)(*)=38;5;220;1=38;5;216'
    '';

in
{
  home = {
    packages = with pkgs; [
      zsh-fzf-tab
      zsh-autosuggestions
      zsh-syntax-highlighting
      zsh-z
    ];

  };
  programs.zsh = {
    enable = true;
    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "history-substring-search"
        # "last-working-dir"
      ];
    };
    initContent = ''
      export PATH=~/tools:~/dev/workspace/tools:/home/kristian/dev/ptools:/home/kristian/dev/tools:~/.local/bin:$PATH:~/.cargo/bin
      alias ws="cd ~/dev/workspace"
      alias c="cd"
      alias ..="cd .."
      alias v="nvim"
      alias k="/home/kristian/dev/kde/build/kde/applications/kate/bin/kate"
      alias l="exa -la --git --icons"
      alias cat='bat'
      alias less='bat'
      alias s="sudo"
      alias so="source"
      alias gs="git status"
      alias gc="git commit -m"
      alias b="docker_builder.py"
      # alias find='/usr/bin/fd'
      alias ff="find . -name"
      alias r2c="r2 -e asm.cpu=cortex"
      alias rgi="rg --no-ignore --iglob !tags "
      alias gsm="submodutil.py 5 | v -c 'set buftype=nofile'"
      alias gsd="git diff --submodule=diff | v -c 'set ft=diff' -c 'set buftype=nofile'"

      alias sst="~/home/super_status.py"
      alias scm="~/home/super_commit_msg.py"
      alias srv="~/home/super_git_review.py"
      alias sbr="~/home/super_branch.py"
      alias sso="~/home/super_git_show.py"
      alias sca="~/home/super_commit_all.py"

      alias vc="v -c 'set buftype=nofile' -c '+normal G'"
      alias vd="v -d"
      alias git='LANG=en_US.UTF-8 git'
      alias t='tmux'
      alias gcap="git add -A && git commit -m \"Inc\" && git push"
      alias rv='sudo -E nvim'
      alias ddo="find -name \*.orig -delete"
      alias dbgs="rsync -razhmv --delete ./ ~/shared/debug --exclude='.git/' --exclude='node_modules/' --exclude='.venv/'"
      alias rr="rax2 -r"

      alias wgu="sudo systemctl stop tailscaled.service && wg-quick up ~/wireguard/SE-Integrity.conf"
      alias wgd="wg-quick down ~/wireguard/SE-Integrity.conf && sudo systemctl start tailscaled.service"

      alias markdown_preview="grip -b"

      # bindkey -v
      # bindkey ii vi-cmd-mode
      # Appends every command to the history file once it is executed
      setopt inc_append_history
      # Taking care of history
      setopt share_history

      setopt EXTENDED_HISTORY
      setopt HIST_EXPIRE_DUPS_FIRST
      setopt HIST_IGNORE_DUPS
      setopt HIST_IGNORE_ALL_DUPS
      setopt HIST_IGNORE_SPACE
      setopt HIST_FIND_NO_DUPS
      setopt HIST_SAVE_NO_DUPS
      setopt HIST_BEEP

      # Accpept suggestions with space
      # bindkey '^ ' autosuggest-accept
      # bindkey '^o' autosuggest-accept
      # Reloads the history whenever you use it
      setopt share_history

      gho() {
          xdg-open "$(git config --get remote.origin.url | sed -E 's#^git@([^:]+):#https://\1/#; s#\.git$##')"
      }

      # fzf keybindings
      # fd - cd to selected directory
      fzvv() {
          local file
          file=$(rg --files --no-ignore | fzf)
          print -s "nvim $file"
          fc -R =(print "nvim $file")
          nvim "$file"
      }

      fzkk() {
          local file
          file=$(rg --files --no-ignore | fzf)
          print -s "k $file"
          fc -R =(print "k $file")
          k "$file"
      }

      fdd() {
        local dir
          dir=$(find ''${1:-.} -path '*/\.*' -prune \
                          -o -type d -print 2> /dev/null | fzf +m) &&
          cd "$dir"
      }

      if [ -n "''${commands[fzf-share]}" ]; then
        source "$(fzf-share)/key-bindings.zsh"
        source "$(fzf-share)/completion.zsh"
      fi

      gccam() {
          if [ -z "$1" ]; then
              echo "Please provide a commit message."
          else
              git add -A && git commit -m "$1" && git push
          fi
      }

      gcam_bind() {
          BUFFER="gccam \"\""
          CURSOR=7
      }

      # zle -N gcam_bind
      # zle -N fdd
      # zle -N fzvv
      # zle -N fzkk
      # bindkey "^S" gcam_bind
      # bindkey "^T" fzvv
      # bindkey "^A" fzkk
      # bindkey '^G' fdd
      # bindkey '^F' fzf-file-widget
      # bindkey "^P" up-line-or-search
      # bindkey "^N" down-line-or-search

      mkdir -p ~/.history
      # Patch history to a shared directory
      HISTFILE=~/.history/.zsh_history

      # Keep mistyped commands out of the history file: skip a line whose
      # command word (after any VAR=x prefixes) is not a known command, or a
      # directory (autocd). Return 2 keeps it in this session so it can be
      # fixed with up-arrow.
      zshaddhistory() {
        setopt localoptions extendedglob
        local -a words=(''${(z)1})
        local w
        for w in $words; do
          [[ $w == [A-Za-z_][A-Za-z0-9_]#=* ]] || break
        done
        [[ $w =~ '^[[:alnum:]._/~+-]+$' ]] || return 0
        w=''${w/#\~/$HOME}
        whence -- "$w" >/dev/null || [[ -d $w ]] || return 2
      }

      function sco() {
        git checkout -f $1
        make submodulesclean
        git clean -xfdf
      }

      # armcompiler6 gdb helper
      function axf_dbg()
      {
          gdb_cmd="gdb-multiarch -ex 'target remote localhost:2331'"
          hex_file=''${1%.*}.hex
          gdb_cmd="$gdb_cmd -ex 'set confirm off'"
          gdb_cmd="$gdb_cmd -ex 'load'"
          gdb_cmd="$gdb_cmd -ex 'monitor SWO EnableTarget 120000000 6000000 1 0'"
          gdb_cmd="$gdb_cmd -ex 'monitor reset'"
          gdb_cmd="$gdb_cmd -ex 'add-symbol-file $1'"
          gdb_cmd="$gdb_cmd -ex 'set \$pc=&Reset_Handler'"
          gdb_cmd="$gdb_cmd -ex 'c'"
          gdb_cmd="$gdb_cmd $hex_file"
          # Start gdb
          eval ''${gdb_cmd}
      }

      # "docker build"
      function db()
      {
          docker_image=$1
          shift
          dcmd="docker run --rm --user 1000:1000 --privileged \
              -w /workspace -v $PWD:/workspace \
              $docker_image /bin/sh -c \"$@\""
          eval ''${dcmd}
      }

      # start working in a docker container
      function ds()
      {
          docker_image=$1
          dcmd="docker run --rm -it \
          --group-add $(stat -c '%g' /var/run/docker.sock) \
          -v /home/kristian/dev/workspace:/home/kristian/dev/workspace \
          -v /var/run/docker.sock:/var/run/docker.sock \
          -v /home/kristian/.history:/home/kristian/.history \
          --privileged=true --name $1 \
          $docker_image \
          /bin/zsh -c \
          \"cd ~/.dot && git pull && \
          cd ~/dev/wiki && git pull && \
          cd ~/dev/workspace && \
          /bin/zsh\""
          eval ''${dcmd}
      }

      function stfu()
      {
          "$@" &> /dev/null < /dev/null &
      }

      function ulg2pile()
      {
        nix develop ~/dev/ulog2param -c bash -c "ulog_params "$1" > \
        params_temp && python ~/dev/ulog2param/patch_params.py params_temp > \
        $(basename "$1" | sed 's/ulg/params/') │  && rm params_temp"
      }

      ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=4'

      export PICO_SDK_PATH=~/dev/pico-sdk

      ${fzf_theme}
      ${ls_colors_bright_mode_hack}

      source ~/.nix-profile/share/fzf-tab/fzf-tab.plugin.zsh
      source ~/.nix-profile/share/zsh-autosuggestions/zsh-autosuggestions.zsh
      source ~/.nix-profile/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
      source ~/.nix-profile/share/zsh-z/zsh-z.plugin.zsh

      ${get_xterm_export(desktop)}
      eval "$(starship init zsh)"
    '';
  };
}
