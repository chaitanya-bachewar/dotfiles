if status is-interactive
    # Commands to run in interactive sessions can go here
end
oh-my-posh init fish --config ~/.config/oh-my-posh/recoolor.omp.json | source

# opencode
fish_add_path "$HOME/.opencode/bin"
export PATH="$HOME/.local/bin:$PATH"
