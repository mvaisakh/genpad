src_prepare() {
	default
}

src_configure() {
	local make_args=(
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