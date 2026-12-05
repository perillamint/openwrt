# SPDX-License-Identifier: GPL-2.0-only

PART_NAME=firmware
REQUIRE_IMAGE_METADATA=1

platform_check_image() {
	case "$(board_name)" in
	iptime,ring-be3600plus)
		# slot image: TF-A FIP header, then HDR2 and the FIT
		[ "$(get_magic_long "$1")" = "010064aa" ] && return 0
		echo "Expected an ipTIME Ring BE3600+ slot image."
		return 1
		;;
	airoha,an7563-evb)
		[ "$(get_magic_long "$1")" = "d00dfeed" ] && return 0
		echo "Expected an AN7563 FIT firmware image."
		return 1
		;;
	esac
	echo "Unsupported board."
	return 1
}

platform_do_upgrade() {
	case "$(board_name)" in
	iptime,ring-be3600plus)
		# OpenWrt lives in the second stock slot; bootflag stays 1
		PART_NAME=tclinux_slave
		default_do_upgrade "$1"
		;;
	*)
		default_do_upgrade "$1"
		;;
	esac
}
