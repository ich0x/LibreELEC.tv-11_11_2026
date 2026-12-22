#!/usr/bin/env bash
set -euo pipefail

archive=${1:?usage: create-liveusb-iso.sh RELEASE.tar}
[[ -f "${archive}" ]] || { echo "Release archive not found: ${archive}" >&2; exit 1; }

image_name=${archive##*/}
image_name=${image_name%.tar}
[[ "${image_name}" =~ ^[A-Za-z0-9._+-]+$ ]] || {
  echo "Unexpected release archive name: ${image_name}" >&2
  exit 1
}
output="target/${image_name}-liveusb.iso"
stage=$(mktemp -d)
trap 'rm -rf "${stage}"' EXIT

tar -xf "${archive}" -C "${stage}"
release="${stage}/${image_name}/target"
for file in KERNEL SYSTEM KERNEL.md5 SYSTEM.md5; do
  [[ -s "${release}/${file}" ]] || {
    echo "Missing ${file} in ${archive}" >&2
    exit 1
  }
  cp "${release}/${file}" "${stage}/${file}"
done
rm -rf "${stage}/${image_name}"

mkdir -p "${stage}/isolinux" "${stage}/EFI/BOOT"
isolinux_bin=$(dpkg -L isolinux | grep -m1 '/isolinux\.bin$')
isohybrid_mbr=$(dpkg -L syslinux-common | grep -m1 '/isohdpfx\.bin$')
ldlinux=$(dpkg -L syslinux-common | grep -m1 '/ldlinux\.c32$')
for file in "${isolinux_bin}" "${isohybrid_mbr}" "${ldlinux}"; do
  [[ -s "${file}" ]] || { echo "Missing boot file: ${file}" >&2; exit 1; }
done
cp "${isolinux_bin}" "${stage}/isolinux/isolinux.bin"
cp "${ldlinux}" "${stage}/isolinux/ldlinux.c32"
cat >"${stage}/isolinux/isolinux.cfg" <<'EOF'
DEFAULT live
PROMPT 0
TIMEOUT 50

LABEL live
  KERNEL /KERNEL
  APPEND boot=LABEL=LEUSB live
EOF

cat >"${stage}/grub.cfg" <<'EOF'
set timeout=5
set default=0

menuentry "LibreELEC LiveUSB" {
  search --no-floppy --label --set=root LEUSB
  linux /KERNEL boot=LABEL=LEUSB grub_live
}
EOF

grub-mkstandalone \
  --format=x86_64-efi \
  --output="${stage}/BOOTX64.EFI" \
  --locales="" \
  --fonts="" \
  --modules="normal linux iso9660 search search_label" \
  "boot/grub/grub.cfg=${stage}/grub.cfg"

esp="${stage}/EFI/BOOT/efiboot.img"
dd if=/dev/zero of="${esp}" bs=1M count=32 status=none
mkfs.vfat -F 16 "${esp}" >/dev/null
mmd -i "${esp}" ::/EFI ::/EFI/BOOT
mcopy -i "${esp}" "${stage}/BOOTX64.EFI" ::/EFI/BOOT/BOOTX64.EFI
rm "${stage}/BOOTX64.EFI"

xorriso -as mkisofs \
  -iso-level 3 \
  -full-iso9660-filenames \
  -volid LEUSB \
  -eltorito-boot isolinux/isolinux.bin \
  -c isolinux/boot.cat \
  -no-emul-boot \
  -boot-load-size 4 \
  -boot-info-table \
  -isohybrid-mbr "${isohybrid_mbr}" \
  -eltorito-alt-boot \
  -e EFI/BOOT/efiboot.img \
  -no-emul-boot \
  -isohybrid-gpt-basdat \
  -o "${output}" \
  "${stage}"

file "${output}" | grep -q 'ISO 9660'
boot_report=$(xorriso -indev "${output}" -report_el_torito as_mkisofs 2>&1)
grep -q 'isolinux/isolinux.bin' <<<"${boot_report}"
grep -q 'EFI/BOOT/efiboot.img' <<<"${boot_report}"
sha256sum "${output}" >"${output}.sha256"
echo "Created ${output}"
