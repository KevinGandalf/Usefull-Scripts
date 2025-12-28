#!/bin/bash
# Script: upgrade-mainline-kernel.sh
# Purpose: Install latest ELRepo mainline kernel on AlmaLinux 9, remove old 5.14 kernels and ignore future updates.

set -e

echo "=== Step 1: Install ELRepo repository ==="
sudo dnf install -y https://www.elrepo.org/elrepo-release-9.el9.elrepo.noarch.rpm

echo "=== Step 2: Install the latest mainline kernel (kernel-ml) ==="
sudo dnf --enablerepo=elrepo-kernel install -y kernel-ml kernel-ml-devel

echo "=== Step 3: Set the new kernel as default ==="
LATEST_KERNEL=$(rpm -q --qf "%{VERSION}-%{RELEASE}.%{ARCH}\n" kernel-ml | sort -V | tail -n1)
sudo grubby --set-default /boot/vmlinuz-$LATEST_KERNEL

echo "Default kernel set to: $LATEST_KERNEL"
echo "You will need to reboot to use the new kernel."

echo "=== Step 4: Remove old 5.14 kernels ==="
OLD_KERNELS=$(rpm -q kernel | grep '^kernel-5.14')
if [ -n "$OLD_KERNELS" ]; then
    echo "Removing old 5.14 kernels:"
    echo "$OLD_KERNELS"
    sudo dnf remove -y --disableexcludes=all $OLD_KERNELS
else
    echo "No old 5.14 kernels found."
fi

echo "=== Step 5: Prevent future kernel updates ==="
if ! grep -q '^exclude=kernel*' /etc/dnf/dnf.conf; then
    echo "exclude=kernel*" | sudo tee -a /etc/dnf/dnf.conf
    echo "Future kernel updates will be ignored."
else
    echo "Kernel exclusion already set in /etc/dnf/dnf.conf"
fi

echo "=== Done ==="
echo "Reboot to start using the new mainline kernel."
