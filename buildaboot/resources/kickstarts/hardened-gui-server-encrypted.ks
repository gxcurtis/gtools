lang en_US.UTF-8
keyboard --vckeymap=us --xlayouts='us'
timezone Etc/UTC --utc
graphical
reboot
firstboot --disable
eula --agreed

network --bootproto=dhcp --device=link --activate
firewall --enable --use-system-defaults

selinux --enforcing
rootpw --allow-ssh --iscrypted $6$1iOgeXqQPU.RaOfZ$LRXopO1YyobOPU.SzAYMwmvsceFjc6PJxWJWf4V93YIfUFYG05ebPrAlzI.W1DNQTLcXCiifoyt8BF/4JMIKB.
 
# Bootloader superuser: eto
bootloader --location=mbr --append="fips=1" --iscrypted --password=grub.pbkdf2.sha512.10000.9C6618B71B3547AC95B5965BE587BA1D5DAAB07832CB73F41716D020FB77CD678CA47704124FAAA6939896D1CEC9D86D276897441F5D518E1BA97C035E7505FB.63BFB1A20B9C1A1E1E57662A4D4B57A4BD72063EDAA84EBDE465571B32ACECB6E1E08AF202EE426CB200B2B35457D9EFFB54257FF6C57DC554522D608C63B658 

user --name=ansible --password=$6$tetlaa3Qkn33PYdD$VJRaISoduN.HBQt2KJJ11pH5OGAsUPeWXJSzZmMYaOTQEDaOorsjnkxYT6giV7eiWbqEnhcj6hbOSUFtzSLVb0 --iscrypted --homedir=/home/ansible --shell=/bin/bash --gecos='Ansible' --groups=wheel

%include /tmp/part-include

%pre --interpreter=/usr/bin/bash --log=/tmp/pre-kickstart.log --erroronfail

partfile="/tmp/part-include"
vgname=rl

# Sizes in MiB
bootefi_size=600
boot_size=1024

# LVM arrays
lv_root=("/" "root" "xfs" 20480)
lv_home=("/home" "home" "xfs" 10240)
lv_scratch=("/scratch" "scratch" "xfs" 2048)
lv_tmp=("/tmp" "tmp" "xfs" 2048)
lv_var=("/var" "var" "xfs" 2048)
lv_vartmp=("/var/tmp" "vartmp" "xfs" 2048)
lv_varlog=("/var/log" "varlog" "xfs" 2048)
lv_journal=("/var/log/journal" "journal" "xfs" 2048)
lv_audit=("/var/log/audit" "audit" "xfs" 2048)
lv_swap=("swap" "swap" "swap" 4096)

# Array of logical volume arrays
LOGVOLS=(lv_root  lv_home  lv_scratch  lv_tmp  lv_var  lv_vartmp  lv_varlog  lv_journal  lv_audit  lv_swap)

# Min/Max disk size in bytes
(( MAX_SIZE = 1024 ** 4 * 3 )) # 3T
(( MIN_SIZE = 0 )) # Calculated
for logvol in "${LOGVOLS[@]}"; do
    declare -n lv="$logvol"
    (( MIN_SIZE += lv[3] ))
done

(( MIN_SIZE = (MIN_SIZE + bootefi_size + boot_size) * 1024 ** 2 ))

# Output logical volumes to partfile
emit_lvm() {
  # Grow LVM storage up to 70% storage capacity
  local disk_size="$1"
  local percent=70
  local percent_size=$(( disk_size / (1024 * 1024) * percent / 100 ))
  local baseline_size=$(( MIN_SIZE / (1024 * 1024) ))
  local scale_factor=$(( percent_size / baseline_size ))
printf '%s\n' "volgroup $vgname pv.01"

for logvol in "${LOGVOLS[@]}"; do
  local -n lv="$logvol"

  # Scale storage up to 'percent'
  (( scale_factor > 1 )) && (( lv[3] *= scale_factor ))

  printf 'logvol %s --vgname=%s --name=%s --fstype=%s --size=%s\n' \
    "${lv[0]}" \
    "${vgname}" \
    "${lv[1]}" \
    "${lv[2]}" \
    "${lv[3]}"
done
}

# Output single disk partition scheme
emit_single() {
    test -n "$1" || exit 1
    local os_disk="$1"

    cat << EOF
ignoredisk --only-use=$os_disk
clearpart --all --initlabel --drives=$os_disk
zerombr

part /boot/efi --fstype=efi --size=$bootefi_size --ondisk=$os_disk
part /boot --fstype=xfs --size=$boot_size --ondisk=$os_disk
part pv.01 --fstype=lvmpv --size=1 --grow --ondisk=$os_disk --encrypted --passphrase=install

EOF
}

# Output double disk raid 1 partition scheme
emit_raid1() {
    test -n "$1" || exit 1
    test -n "$2" || exit 2
    local os_disk1="$1"
    local os_disk2="$2"

    cat << EOF
ignoredisk --only-use=$os_disk1,$os_disk2
clearpart --all --initlabel --drives=$os_disk1,$os_disk2
zerombr

part raid.01 --size=$bootefi_size --ondisk=$os_disk1
part raid.02 --size=$bootefi_size --ondisk=$os_disk2
raid /boot/efi --device=md0 --level=1 --fstype=efi raid.01 raid.02

part raid.11 --size=$boot_size --ondisk=$os_disk1
part raid.12 --size=$boot_size --ondisk=$os_disk2
raid /boot --device=md1 --level=1 --fstype=xfs raid.11 raid.12

part raid.21 --size=1 --grow --ondisk=$os_disk1
part raid.22 --size=1 --grow --ondisk=$os_disk2
raid pv.01 --device=md2 --level=1 --fstype=lvmpv raid.21 raid.22 --encrypted --passphrase=install

EOF
}

filtered_disks=()
smallest_disk=''
smallest_disk_size=0

# Filter for qualified disks
while read -r name size removable; do
    ((removable == 0)) || continue
    [[ "$name" =~ ^(vd|sd|nvme) ]] || continue
    (( MIN_SIZE <= size && size <= MAX_SIZE )) || continue

    if (( smallest_disk_size == 0 || size < smallest_disk_size )); then
    # Set initial smallest disk
        smallest_disk="$name"
        smallest_disk_size="$size"
        filtered_disks=("$smallest_disk")
    elif (( smallest_disk_size == size )); then
        filtered_disks+=("$name")
    else
        continue
    fi
done < <(lsblk -ndbo NAME,SIZE,RM)

num_disks="${#filtered_disks[@]}"

if [[ $num_disks -lt 1 ]]; then
    printf 'ERROR: NO DISKS FOUND!\n'
    exit 1
elif [[ $num_disks -eq 1 ]]; then
    emit_single "${filtered_disks[0]}" > "$partfile"
else
    emit_raid1 "${filtered_disks[0]}" "${filtered_disks[1]}" > "$partfile"
fi

emit_lvm "$smallest_disk_size" >> "$partfile"

%end

%packages
@^graphical-server-environment
@graphical-admin-tools
@debugging
@development
@performance
@network-tools
@security-tools
@system-tools
ansible-core
bash-completion
info
python3.14
python3.14-pip
tmux
wget

%end

%post --interpreter=/usr/bin/bash --log=/root/post-kickstart.log

echo "ansible ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/ansible

# Configure bootloader user: eto
sed -i \
    -e 's/set superusers="root"/set superusers="eto"/' \
    -e 's/password_pbkdf2 root /password_pbkdf2 eto /' \
    /etc/grub.d/01_users

grub2-mkconfig -o /boot/grub2/grub.cfg

# Configure firewalld default zone
target_zone=drop

firewall-offline-cmd --list-ports | xargs -n1 -r firewall-offline-cmd --zone="$target_zone" --add-service=
firewall-offline-cmd --list-services | xargs -n1 -r firewall-offline-cmd --zone="$target_zone" --add-port=

firewall-offline-cmd --zone="$target_zone" --add-icmp-block-inversion
firewall-offline-cmd --zone="$target_zone" --add-icmp-block={echo-{request,reply},time-exceeded,destination-unreachable,parameter-problem}

firewall-offline-cmd --set-default-zone="$target_zone"

# Selinux relabel
touch /.autorelabel

# Ansible Lockdown via python venv
setup_ansible_venv() {
    if python3.14 --version 2> /dev/null; then
        PYTHON="python3.14"
    elif python3.13 --version 2> /dev/null; then
        PYTHON="python3.13"
    elif python3.12 --version 2> /dev/null; then
        PYTHON="python3.12"
    elif python3.11 --version 2> /dev/null; then
        PYTHON="python3.11"
    elif python3.10 --version 2> /dev/null; then
        PYTHON="python3.10"
    else
        PYTHON="python3"
    fi

    VENV=/root/ansible-venv

    $PYTHON -m venv $VENV

    VENV_PYTHON=$VENV/bin/python3

    $VENV_PYTHON -m pip install \
        ansible-core \
        dnspython \
        lxml \
        jmespath \
        netaddr \
        passlib

    $VENV/bin/ansible-galaxy collection install \
        --force \
        --collections-path $VENV/collections \
        ansible.posix \
        ansible.netcommon \
        ansible.utils \
        community.general \
        community.crypto \
        fedora.linux_system_roles

    $VENV/bin/ansible-galaxy role install \
        --force \
        --roles-path $VENV/roles \
        ansible-lockdown.rhel10_stig \
        ansible-lockdown.rhel9_stig \
        ansible-lockdown.rhel8_stig

    mkdir -p $VENV/playbooks/vars
}

make_ansible_config() {
    cat > $VENV/ansible.cfg <<EOF
[defaults]
inventory = 'localhost,'
roles_path = $VENV/roles
collection_path = $VENV/collections

[connection]
pipelining = true
EOF
}

make_ansible_playbook() {
    cat > $VENV/playbooks/el-lockdown.yml <<EOF
---
- name: Enterprise Linux Ansible Lockdown
  hosts: all
  connection: local
  roles:
    - role: ansible-lockdown.rhel9_stig
      rhel9stig_disruption_high: true
      rhel9stig_sshd_config_permitroot: 'yes'
      rhel9stig_grub_superuser: eto
      rhel9stig_set_bootloader_password: true
      rhel9stig_bootloader_password_hash: 'grub.pbkdf2.sha512.10000.1D9BC366895C96B1573AE46E9BD4EA00CAE0B63900DF3F32A7307935BC18897D36F6881A999689C2D5BE26CD6B0DFD092B781A7E07F4B5EDA324C066F9D5AE18.97961629747E39900486D1B3E2E059D82F1EB10D69ECC6B55C694D406D1285DB37AA5A7F5AFCB14EB71DC2737A3392301085DF57D3F8679DC4181F44DB97D248'
      rhel9stig_audit_conf_disk_error_action: SYSLOG
      rhel9stig_audit_conf_disk_full_action: SYSLOG
      rhel9stig_sudoers_exclude_nopasswd_list:
        - ansible
      rhel_09_255045: false
      rhel_09_411080: false
EOF
}

setup_ansible_venv
make_ansible_config
make_ansible_playbook

export ANSIBLE_CONFIG=$VENV/ansible.cfg

$VENV/bin/ansible-playbook -e 'ansible_python_interpeter=/usr/bin/python3' "$VENV/playbooks/el-lockdown.yml"

dnf upgrade -y
%end
