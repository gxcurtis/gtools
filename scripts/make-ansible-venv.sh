#!/usr/bin/bash
ANSIBLE_VENV=/root/ansible-venv

if [[ ! -d "$ANSIBLE_VENV" ]]; then
    for py in python3{.{14..10},}; do
        if "$py" --version; then
            "$py" -m venv "$ANSIBLE_VENV"
            break
        fi
    done
fi

mkdir -p "$ANSIBLE_VENV/playbooks/vars"

cat > "$ANSIBLE_VENV/ansible.cfg" <<EOF
[defaults]
inventory = 'localhost,'
log_path = /root/ansible.log
roles_path = $ANSIBLE_VENV/roles
collections_path = $ANSIBLE_VENV/collections

[connection]
pipelining = true
EOF

cat > "$ANSIBLE_VENV/requirements.txt" <<EOF
ansible-core
ansible-runner
dnspython
jmespath
lxml
mitogen
netaddr
passlib
EOF

ansible-galaxy collection install -f \
    -p "$ANSIBLE_VENV/collections" \
    ansible.netcommon \
    ansible.posix \
    ansible.utils \
    community.crypto \
    community.general

ansible-galaxy role install -f \
    -p "$ANSIBLE_VENV/roles" \
    ansible-lockdown.rhel9_stig

