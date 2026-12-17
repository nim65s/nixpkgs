{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  nix-update-script,

  # nativeBuildInputs
  nanobind,

  # propagatedBuildInputs
  suitesparse,
  eigen,
  jrl-cmakemodules,

  # dependencies
  numpy,

  # checkInputs
  pytest,
  scipy,

  fontconfig,
  testers,
}:

buildPythonPackage (finalAttrs: {
  pname = "nanoeigenpy";
  version = "0.5.0";
  pyproject = false; # Built with cmake

  src = fetchFromGitHub {
    # owner = "Simple-Robotics";
    repo = "nanoeigenpy";
    # tag = "v${finalAttrs.version}";
    # hash = "sha256-FWNIZFzY7BXC3vQKsIUFIJr3dQ8V1+OOmt5mKQP9/3M=";
    owner = "nim65s";
    rev = "56a0d94d6a74eb8118f50bf6c9d70f056e277615";
    hash = "sha256-5MZGfGR7oe6x8wEjMlDKDWKN/ILYs9QpLvN6BGhOlhQ=";
  };

  outputs = [
    "dev"
    "doc"
    "out"
  ];

  cmakeFlags = jrl-cmakemodules.docsCmakeFlags ++ [
    (lib.cmakeBool "INSTALL_DOCUMENTATION" true)
    (lib.cmakeBool "BUILD_TESTING" finalAttrs.finalPackage.doInstallCheck)
    (lib.cmakeBool "BUILD_WITH_CHOLMOD_SUPPORT" true)
    # Accelerate support in eigen requires
    # https://gitlab.com/libeigen/eigen/-/merge_requests/856
    # which is not in the current eigen v3.4.0-unstable-2022-05-19
    # (lib.cmakeBool "BUILD_WITH_ACCELERATE_SUPPORT" stdenv.hostPlatform.isDarwin)
  ];

  buildInputs = [ jrl-cmakemodules ];
  nativeBuildInputs = jrl-cmakemodules.docsNativeBuildInputs ++ [ nanobind ];
  propagatedBuildInputs = [
    suitesparse
    eigen
  ];

  dependencies = [
    numpy
  ];

  nativeInstallCheckInputs = [
    pytest # cmake wants pytest executable
  ];

  installCheckInputs = [
    pytest
    scipy
  ];

  installCheckTarget = "test";

  pythonImportsCheck = [ "nanoeigenpy" ];

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      cmake-config = testers.hasCmakeConfigModules {
        package = finalAttrs.finalPackage;
      };
    };
  };

  # Fontconfig error: Cannot load default config file
  env.FONTCONFIG_FILE = "${fontconfig.out}/etc/fonts/fonts.conf";

  meta = {
    description = "Support library for bindings between Eigen in C++ and Python, based on nanobind";
    homepage = "https://github.com/Simple-Robotics/nanoeigenpy";
    changelog = "https://github.com/Simple-Robotics/nanoeigenpy/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ nim65s ];
    platforms = lib.platforms.unix ++ lib.platforms.windows;
    cmakeConfigModules = [ "nanoeigenpy" ];
  };
})
