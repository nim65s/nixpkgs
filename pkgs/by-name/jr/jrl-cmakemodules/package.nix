{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  cmake,
  bashNonInteractive,

  # docs
  doxygen,
  graphviz,
  ghostscript,
  pdf2svg,
  pkg-config,
  texliveBasic,
  writableTmpDirAsHomeHook,

  # tests
  catch2_3,
  cppad,
  gmp,
  llvmPackages,
  matio,
  mpfr,
  python3Packages,
  simde,
  suitesparse,
  testers,
}:

let
  doxygenTexlive = texliveBasic.withPackages (ps: [
    ps.newunicodechar
    ps.stmaryrd
    ps.xcolor
  ]);
in

stdenv.mkDerivation (finalAttrs: {
  pname = "jrl-cmakemodules";
  version = "2.4.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "jrl-umi3218";
    repo = "jrl-cmakemodules";
    # tag = "v${finalAttrs.version}";
    # hash = "sha256-PX4umhwIXEJqFbvhYZM1WqiPqZ8RJgvFvtroxGDg9mU=";
    rev = "f2a7ccb38fc279bd1ebe2df17787410bb2fee2a5"; # almost 2.5.0
    hash = "sha256-d9O2t/RSmC7muoPIwtdR27880qGj259wtxfoM5502Vc=";
  };

  buildInputs = [ bashNonInteractive ];

  nativeBuildInputs = [ cmake ];

  cmakeFlags = [
    (lib.cmakeBool "JRL_CMAKEMODULES_GENERATE_API_DOC" true)
    (lib.cmakeBool "JRL_CMAKEMODULES_BUILD_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeBool "JRL_CMAKEMODULES_ENABLE_TEST_CPPAD" true)
    (lib.cmakeBool "JRL_CMAKEMODULES_ENABLE_TEST_CPPADCG" false) # wait for #390728
    (lib.cmakeBool "JRL_CMAKEMODULES_ENABLE_TEST_GMP" true)
    (lib.cmakeBool "JRL_CMAKEMODULES_ENABLE_TEST_MPFR" true)
  ];

  doCheck = true;

  nativeCheckInputs = [ python3Packages.pytest ];

  checkInputs = [
    catch2_3
    cppad
    gmp
    matio
    mpfr
    python3Packages.boost
    python3Packages.nanobind
    python3Packages.numpy
    simde
    suitesparse
  ]
  ++ lib.optionals stdenv.cc.isClang [
    # Otherwise `FindCHOLMOD` fails
    # Could NOT find OpenMP_C (missing: OpenMP_C_FLAGS OpenMP_C_LIB_NAMES)
    llvmPackages.openmp
  ];

  passthru = {
    updateScript = nix-update-script { };
    docsNativeBuildInputs = [
      cmake
      doxygen
      doxygenTexlive
      graphviz
      ghostscript
      pdf2svg
      pkg-config
      writableTmpDirAsHomeHook
    ];
    docsCmakeFlags = [
      (lib.cmakeFeature "DOXYGEN_FORMULA_FONTSIZE" "13")
      (lib.cmakeFeature "DOXYGEN_HTML_FORMULA_FORMAT" "svg")
      (lib.cmakeFeature "DOXYGEN_HTML_OUTPUT" "doxygen-html")
      (lib.cmakeBool "DOXYGEN_USE_MATHJAX" false)
      (lib.cmakeBool "BUILD_DOCUMENTATION" true)
      (lib.cmakeBool "INSTALL_DOCUMENTATION" true)
    ];
    tests = {
      cmake-config = testers.hasCmakeConfigModules {
        package = finalAttrs.finalPackage;
      };
    };
  };

  meta = {
    description = "CMake utility toolbox";
    homepage = "https://github.com/jrl-umi3218/jrl-cmakemodules";
    changelog = "https://github.com/jrl-umi3218/jrl-cmakemodules/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.lgpl3Plus;
    maintainers = [ lib.maintainers.nim65s ];
    platforms = lib.platforms.all;
    cmakeConfigModules = [ "jrl-cmakemodules" ];
  };
})
