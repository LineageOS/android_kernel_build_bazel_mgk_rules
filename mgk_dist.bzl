# SPDX-License-Identifier: GPL-2.0-only

"""
Defines a flat dist directory with only the files that a device needs.
"""

load("//build/bazel_common_rules/dist:dist.bzl", "copy_to_dist_dir")

def define_mgk_dist(name, project, files, common_modules, common_user_modules):
    """Defines {name}_dist and {name}_uapi_headers_dist for the user build.

    Args:
        name: Prefix of the dist targets, e.g. the platform name.
        project: Name of the define_mgk() target.
        files: Names of the files to ship. The build fails if one is missing.
        common_modules: The common_modules of define_mgk().
        common_user_modules: The common_user_modules of define_mgk().
    """
    base = ":{}_kernel_aarch64.user".format(project)
    device = ":{}.user".format(project)

    native.genrule(
        name = "{}_dist_files".format(name),
        srcs = [
            base,
            device,
            ":{}_customer_modules_install.user".format(project),
            ":{}_system_dlkm_modules_load.user".format(project),
        ] + ["{}/{}".format(base, m) for m in common_modules] +
        ["{}/{}".format(device, m) for m in common_user_modules if m not in common_modules],
        outs = ["{}_dist_files/{}".format(name, f) for f in files],
        cmd = """
            for f in $(SRCS); do
                case "$(OUTS) " in
                    *"/$${{f##*/}} "*) cp $$f $(RULEDIR)/{}_dist_files/ ;;
                esac
            done
        """.format(name),
    )

    copy_to_dist_dir(
        name = "{}_dist".format(name),
        data = [":{}_dist_files".format(name)],
        flat = True,
    )

    native.alias(
        name = "{}_uapi_headers_dist".format(name),
        actual = ":{}_customer_uapi_headers_dist".format(project),
    )
