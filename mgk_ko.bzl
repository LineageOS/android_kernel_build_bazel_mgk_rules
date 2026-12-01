load(
    "//build/kernel/kleaf:kernel.bzl",
    "kernel_module",
)
load(
    ":mgk.bzl",
    "kernel_versions_and_projects",
)

def define_mgk_ko(
        name,
        srcs = None,
        outs = None,
        deps = [],
        vendor = None):
    if not vendor:
        vendor = native.package_name().split("/")[1]
    if srcs == None:
        srcs = native.glob(
            [
                "**/*.c",
                "**/*.h",
                "**/Kbuild",
                "**/Makefile",
            ],
            exclude = [
                ".*",
                ".*/**",
            ],
        )
    if outs == None:
        outs = [name + ".ko"]
    device_modules_dir = "vendor/{}/modules".format(vendor)
    for projects in kernel_versions_and_projects.values():
        for project in projects.split(" "):
            for build in ["eng", "userdebug", "user", "ack"]:
                kernel_module(
                    name = "{}.{}.{}".format(name, project, build),
                    srcs = srcs,
                    outs = outs,
                    kernel_build = "//{}:{}.{}".format(device_modules_dir, project, build),
                    deps = [
                        "//{}:{}_modules.{}".format(device_modules_dir, project, build),
                    ] + ["{}.{}.{}".format(m, project, build) for m in deps],
                )

