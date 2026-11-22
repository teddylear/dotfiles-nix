fmt:
    stylua nvim/.config/nvim/
    alejandra module/
    alejandra system/
    alejandra flake.nix

update-nix:
	nix flake update

personal-laptop:
	sudo darwin-rebuild switch --flake ".#personal-laptop"

personal-laptop-old:
	sudo darwin-rebuild switch --flake ".#personal-laptop-old"

business-laptop:
	sudo darwin-rebuild switch --flake ".#business-laptop"

ansible-final-touches:
    @echo "==> Running ansible..."
    ANSIBLE_NOCOWS=1 ansible-playbook ansible/local.yml

ansible-final-touches-nvim:
    @echo "==> Running ansible..."
    ANSIBLE_NOCOWS=1 ansible-playbook ansible/local.yml --tags "nvim"

ansible-final-touches-rex:
    @echo "==> Setting up Rex..."
    ANSIBLE_NOCOWS=1 ansible-playbook ansible/local.yml --tags "rex"

ansible-final-touches-pi-extensions:
    @echo "==> Installing pinned Pi extensions..."
    ANSIBLE_NOCOWS=1 ansible-playbook ansible/local.yml --tags "pi-extensions"

ansible-final-touches-fish:
    @echo "==> Running ansible..."
    ANSIBLE_NOCOWS=1 ansible-playbook ansible/local.yml --tags "fish"

update-nvim-plugins: ansible-final-touches-nvim
    @echo "==> Running update on nvim plugins..."
    nvim --headless "+Lazy! sync" +qa

sync-nvim-plugins: ansible-final-touches
    @echo "==> Running sync on  nvim plugins..."
    nvim --headless "+Lazy! restore" +qa

ubuntu-update:
    @echo "==> Ubuntu update..."
    sudo apt update
    sudo apt upgrade
    sudo apt autoremove

stow:
    stow -R nvim
    stow -R alacritty
    stow -R aerospace

stow-pi-settings:
    mkdir -p ~/.pi/agent
    ln -sfn "{{justfile_directory()}}/pi/.pi/agent/settings.json" ~/.pi/agent/settings.json

stow-pi-mcp:
    mkdir -p ~/.pi/agent
    ln -sfn "{{justfile_directory()}}/pi/.pi/agent/mcp.json" ~/.pi/agent/mcp.json

stow-pi-theme:
    mkdir -p ~/.pi/agent
    ln -sfn "{{justfile_directory()}}/pi/.pi/agent/themes" ~/.pi/agent/themes

stow-pi-plannotator:
    mkdir -p ~/.pi/agent ~/.plannotator
    ln -sfn "{{justfile_directory()}}/pi/.pi/agent/plannotator.json" ~/.pi/agent/plannotator.json
    ln -sfn "{{justfile_directory()}}/pi/.plannotator/config.json" ~/.plannotator/config.json

stow-pi-skills:
    mkdir -p ~/.pi/agent/skills
    ln -sfn "{{justfile_directory()}}/pi/.pi/agent/skills/hunk-review" ~/.pi/agent/skills/hunk-review

stow-pi-extensions:
    ANSIBLE_NOCOWS=1 ansible-playbook "{{justfile_directory()}}/ansible/local.yml" --tags "pi-extensions"

stow-pi: stow-pi-settings stow-pi-mcp stow-pi-theme stow-pi-plannotator stow-pi-skills stow-pi-extensions

personal-stow: stow stow-pi
    stow -R hunk
    stow -R herdr
    stow -R rex
