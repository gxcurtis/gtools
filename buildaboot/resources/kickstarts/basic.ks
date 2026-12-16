lang en_US.UTF-8
keyboard --vckeymap=us --xlayouts='us'
timezone Etc/UTC --utc
text
reboot
firstboot --disable
eula --agreed

network --bootproto=dhcp --device=link --activate
rootpw --allow-ssh --iscrypted $6$1iOgeXqQPU.RaOfZ$LRXopO1YyobOPU.SzAYMwmvsceFjc6PJxWJWf4V93YIfUFYG05ebPrAlzI.W1DNQTLcXCiifoyt8BF/4JMIKB.
 
# Bootloader superuser: eto
bootloader --location=mbr --iscrypted --password=grub.pbkdf2.sha512.10000.9C6618B71B3547AC95B5965BE587BA1D5DAAB07832CB73F41716D020FB77CD678CA47704124FAAA6939896D1CEC9D86D276897441F5D518E1BA97C035E7505FB.63BFB1A20B9C1A1E1E57662A4D4B57A4BD72063EDAA84EBDE465571B32ACECB6E1E08AF202EE426CB200B2B35457D9EFFB54257FF6C57DC554522D608C63B658 

zerombr
clearpart --all --initlabel
autopart

%packages
@core
tmux
vim

dnf upgrade -y
%end

