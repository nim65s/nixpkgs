{
  lib,
  stdenv,
  fetchFromGitHub,

  cmake,
  doxygen,

  blas,
  lapack,

  freeglut,
  libglvnd,
  libGLU,
  libxmu,
  libxi,

  ctestCheckHook,

  nix-update-script,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "simbody";
  version = "3.9";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "simbody";
    repo = "simbody";
    tag = "Simbody-${finalAttrs.version}";
    hash = "sha256-MAP1qYaUXX408mqf/drQQOhF6CPsOGgXbcMlqYuZTHU=";
  };

  nativeBuildInputs = [
    cmake
    doxygen
  ];

  buildInputs = [
    freeglut
    libglvnd
    libGLU
    libxmu
    libxi
  ];

  propagatedBuildInputs = [
    blas
    lapack
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!stdenv.hostPlatform.isStatic))
    (lib.cmakeBool "BUILD_TESTING" finalAttrs.finalPackage.doCheck)
  ];

  doCheck = true;

  nativeCheckInputs = [
    ctestCheckHook
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      cmake-config = testers.hasCmakeConfigModules {
        package = finalAttrs.finalPackage;
      };
      pkg-config = testers.hasPkgConfigModules {
        package = finalAttrs.finalPackage;
      };
    };
  };

  meta = {
    description = "High-performance C++ multibody dynamics/physics library for simulating articulated biomechanical and mechanical systems like vehicles, robots, and the human skeleton";
    homepage = "https://github.com/simbody/simbody";
    changelog = "https://github.com/simbody/simbody/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ nim65s ];
    platforms = lib.platforms.unix ++ lib.platforms.windows;
    cmakeConfigModules = [ "Simbody" ];
    pkgConfigModules = [ "simbody" ];
  };
})
