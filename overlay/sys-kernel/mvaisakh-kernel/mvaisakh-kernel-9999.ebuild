EAPI=8

inherit git-r3

DESCRIPTION="Custom Linux kernel for GenPad"
HOMEPAGE="https://www.kernel.org/"
EGIT_REPO_URI="https://github.com/torvalds/linux.git"
EGIT_CLONE_TYPE="shallow"

LICENSE="GPL-2"
SLOT="0"
IUSE="+savedconfig"

BDEPEND="
	llvm-core/clang
	llvm-core/lld
	sys-devel/bc
	virtual/libelf
"

src_prepare() {
	default
}

src_configure() {
	local make_args=(
		ARCH=x86_64
		O="${WORKDIR}/build"
		LLVM="${LLVM:-1}"
		LLVM_IAS="${LLVM_IAS:-1}"
		LD="${LD:-ld.lld}"
	)

	mkdir -p "${WORKDIR}/build"
	cp "${GENPAD_DEFCONFIG:-/kernel/genpad_defconfig}" "${WORKDIR}/build/.config"
	emake "${make_args[@]}" olddefconfig
	grep -E 'CONFIG_(CC_IS_CLANG|LTO_CLANG|DRM_AMDGPU|LOCALVERSION)=' "${WORKDIR}/build/.config" || true
}

src_compile() {
	local make_args=(
		ARCH=x86_64
		O="${WORKDIR}/build"
		LLVM="${LLVM:-1}"
		LLVM_IAS="${LLVM_IAS:-1}"
		LD="${LD:-ld.lld}"
	)

	emake "${make_args[@]}"
}

src_install() {
	local make_args=(
		ARCH=x86_64
		O="${WORKDIR}/build"
		LLVM="${LLVM:-1}"
		LLVM_IAS="${LLVM_IAS:-1}"
		LD="${LD:-ld.lld}"
		INSTALL_MOD_PATH="${ED}"
	)

	emake "${make_args[@]}" modules_install
	local kver
	kver=$(<"${WORKDIR}/build/include/config/kernel.release")
	insinto "/usr/src/linux-${kver}"
	doins "${WORKDIR}/build/.config"
	insinto "/boot"
	newins "${WORKDIR}/build/arch/x86/boot/bzImage" "vmlinuz-${kver}"
}
