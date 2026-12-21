VENV=/root/ansible-venv
PIP_PKGS=(
    ansible-core
    ansible-lint
    dnspython
    jmespath
    lxml
    mitogen
    netaddr
    passlib
    selinux
)
COLLECTIONS=(
    ansible.netcommon
    ansible.posix
    ansible.utils
    community.crypto
    community.general
    fedora.linux_system_roles
)
ROLES=(
    ansible-lockdown.rhel10_stig    
    ansible-lockdown.rhel9_stig    
    ansible-lockdown.rhel8_stig    
)

for py in python3.{14..10}; do
    if "$py" --version 2>/dev/null; then
    
        python="$py"
        break
    fi
done

"$python" -m venv "$VENV"

"$VENV/bin/python3" -m pip install "${PIP_PKGS[@]}"

"$VENV/bin/ansible-galaxy" collection install -f -p "$VENV/collections" "${COLLECTIONS[@]}"

"$VENV/bin/ansible-galaxy" role install -f -p "$VENV/roles" "${ROLES[@]}"

mkdir -p "$VENV/playbooks/vars"

PB=el9-lockdown.yml
VARS_FILE=lockdown_vars.yml

cat > "$VENV/playbooks/vars/$VARS_FILE" <<EOF
# Lockdown Variables
rhel9stig_cat1: true
rhel9stig_cat2: true
rhel9stig_cat3: true
rhel9stig_disruption_high: true
rhel9stig_gui_approved: true
rhel9stig_sshd_config_permitroot: 'yes'
rhel9stig_audit_conf_disk_error_action: SYSLOG 
rhel9stig_audit_conf_disk_full_action: SYSLOG
rhel9stig_sudoers_exclude_nopasswd_list: ['ansible']
rhel_09_411080: false
EOF

cat > "$VENV/playbooks/$PB" <<EOF
---
- name: RHEL 9 Lockdown
  hosts: localhost
  connection: local
  vars_files:
    - $VARS_FILE
  roles:
    - ansible-lockdown.rhel9_stig 
EOF

export ANSIBLE_ROLES_PATH="$VENV/roles"
export ANSIBLE_COLLECTIONS_PATH="$VENV/collections"
export ANSIBLE_DISPLAY_SKIPPED_HOSTS=false
export ANSIBLE_DISPLAY_OK_HOSTS=false
export ANSIBLE_GATHERING=smart
export ANSIBLE_PIPELINING=true
export ANSIBLE_STRATEGY=mitogen_linear
export ANSIBLE_STRATEGY_PLUGINS="$VENV/lib/$python/site-packages/ansible_mitogen/plugins/strategy"
export ANSIBLE_RUN_VARS_PLUGINS=start

"$VENV/bin/ansible-playbook" \
    -e "ansible_interpreter_python=/usr/bin/python3" \
    "$VENV/playbooks/$PB"
