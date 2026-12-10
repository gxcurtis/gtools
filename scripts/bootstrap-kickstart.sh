#!/usr/bin/env bash

BASEURL='http://__SERVER__'
WHEELHOUSE="$BASEURL/python/wheelhouse"
PYTHON='python3.14'
VENV='/root/ansible-venv'
PLAYBOOK="$VENV/playbooks/el9-lockdown.yml"

pre_tasks() {
    if ! rpm -q "$PYTHON" >/dev/null; then
        dnf install -y "$PYTHON"
    fi
    
    "$PYTHON" -m venv "$VENV"

    curl -fsS "$BASEURL/bootstrap-bundle.tar.gz" | tar -xz -C "$VENV"

    source "$VENV/bin/activate"
}

pip_installs() {

    pip install \
        --no-index \
        --find-links "$WHEELHOUSE" \
        -r "$VENV"/*requirements.txt
}

galaxy_installs() {
    for i in collection role; do
        "$VENV"/bin/ansible-galaxy \
            "$i" install -f \
            -p "$VENV/${i}s" \
            -r "$VENV/requirements.yml"
    done
}

run_playbook() {
    export ANSIBLE_CONFIG="$VENV/ansible.cfg"
    local playbook="$1"

    "$VENV"/bin/ansible-playbook \
        --inventory 'localhost,' \
        --connection local \
        --extra-args 'ansible_python_interpreter=/usr/bin/python3' \
        "$playbook"
}

main() {
    pre_tasks
    pip_installs 
    galaxy_installs
    run_playbook "$PLAYBOOK"
    return 0
}

main

