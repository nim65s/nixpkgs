{
  lib,

  buildPythonPackage,
  fetchFromGitHub,
  fontconfig,
  stdenv,

  # buildInputs
  boost,
  jrl-cmakemodules,
  suitesparse,

  # propagatedBuildInputs
  eigen,
  numpy,

  # checks
  scipy,
  testers,

  # options
  withAccelerate ? stdenv.hostPlatform.isDarwin && (lib.versionAtLeast eigen.version "3.4.90"),
  withCholmod ? false,
}:
buildPythonPackage (finalAttrs: {
  pname = "eigenpy";
  version = "4.0.0";
  pyproject = false; # Built with cmake

  src = fetchFromGitHub {
    owner = "stack-of-tasks";
    repo = "eigenpy";
    # tag = "v${finalAttrs.version}";
    # hash = "sha256-sD2j+u1nmDAoOT7b1QDaCabmmpIApuj9aIhfjqKc2Kg=";
    rev = "7ba3b92bf58124d64d3e492898a9c93688639671"; # https://github.com/stack-of-tasks/eigenpy/pull/682
    hash = "sha256-/FOtzl+gKrU+hZCGPCcppHyhJvaCc5itFVPlfoVHybM=";
  };

  outputs = [
    "dev"
    "doc"
    "out"
  ];

  cmakeFlags = jrl-cmakemodules.docsCmakeFlags ++ [
    (lib.cmakeBool "BUILD_TESTING" finalAttrs.finalPackage.doInstallCheck)
    (lib.cmakeBool "BUILD_TESTING_SCIPY" finalAttrs.finalPackage.doInstallCheck)
    (lib.cmakeBool "BUILD_WITH_CHOLMOD_SUPPORT" withCholmod)
    (lib.cmakeBool "BUILD_WITH_ACCELERATE_SUPPORT" withAccelerate)
    (lib.cmakeBool "GENERATE_PYTHON_STUBS" true)
  ];

  # Fontconfig error: Cannot load default config file: No such file: (null)
  env.FONTCONFIG_FILE = "${fontconfig.out}/etc/fonts/fonts.conf";

  # Fontconfig error: No writable cache directories
  preBuild = ''
    export XDG_CACHE_HOME=$(mktemp -d)
  '';

  nativeBuildInputs = jrl-cmakemodules.docsNativeBuildInputs;

  buildInputs = [
    jrl-cmakemodules
  ]
  ++ lib.optional withCholmod suitesparse;

  propagatedBuildInputs = [
    boost
    eigen
    numpy
  ];

  pythonImportsCheck = [ "eigenpy" ];

  checkInputs = [
    scipy
  ];

  passthru = {
    inherit withCholmod;
    tests = {
      cmake-config = testers.hasCmakeConfigModules {
        package = finalAttrs.finalPackage;
      };
    };
  };

  doInstallCheck = true;
  installCheckTarget = "test";

  meta = {
    description = "Bindings between Numpy and Eigen using Boost.Python";
    homepage = "https://github.com/stack-of-tasks/eigenpy";
    changelog = "https://github.com/stack-of-tasks/eigenpy/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [
      nim65s
      wegank
    ];
    platforms = lib.platforms.unix;
    cmakeConfigModules = [ "eigenpy" ];
  };
})
