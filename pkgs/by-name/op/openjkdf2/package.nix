{ lib
, stdenv
, fetchFromGitHub
, cmake
, pkg-config
, SDL2
, SDL2_mixer
, git
, gtk3
, openal
, glew
# , gamenetworkingsockets
, freeglut
, curl
, protobuf
, libsysprof-capture
, pcre2
, python3
, libGL
, libGLU
, zlib
, libpng
, physfs
, llvmPackages
}:

llvmPackages.stdenv.mkDerivation (finalAttrs: {
  pname = "openjkdf2";
  version = "0.9.6";

  src = fetchFromGitHub {
    owner = "shinyquagsire23";
    repo = "OpenJKDF2";
    rev = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-wyIcpcNxh7Tj4mTBnciDAAUuXX3FJKTIImIfqTqZMA8=";
  };

  patches = [
    ./system-sdl2.patch
  ];

  strictDeps = true;

  postPatch = ''
    # Three clang-specific one-liners
    substituteInPlace src/Primitives/rdVector.c \
      --replace-fail 'rdVector_Copy3(v, &rdroid_zeroVector2);' 'rdVector_Copy2(v, &rdroid_zeroVector2);'
    substituteInPlace src/Win95/Video.c \
      --replace-fail 'stdDisplay_SetGammaTable(10, aGammaTable);' 'stdDisplay_SetGammaTable(10, (double*)aGammaTable);'
    substituteInPlace src/Win95/stdGob.c \
      --replace-fail '__wcsncpy(out, (char*)(f->pMemory + f->seekOffs), to_read / sizeof(wchar_t));' \
                     '__wcsncpy(out, (const wchar_t*)(f->pMemory + f->seekOffs), to_read / sizeof(wchar_t));'
  '';

  nativeBuildInputs = [
    cmake
    git
    pkg-config
    (python3.withPackages (ps: [ ps.cogapp ]))
  ];

  buildInputs = [
    openal
    glew
    freeglut
    SDL2
    SDL2_mixer
    curl
    gtk3
    # gamenetworkingsockets
    protobuf
    libsysprof-capture
    pcre2
    libGL
    libGLU
    zlib
    libpng
    physfs
  ];

  cmakeFlags = [
    "-DBUILD_GNS=OFF"
    "-DUSE_EXTERNAL_PROTOBUF=ON"
    "-DProtobuf_PROTOC_EXECUTABLE=${protobuf}/bin/protoc"
    "-DSDL2_LIBRARY=${SDL2}/lib/libSDL2.so"
    "-DSDL2_INCLUDE_DIR=${SDL2.dev}/include/SDL2"
    "-DSDL2_MIXER_LIBRARY=${SDL2_mixer}/lib/libSDL2_mixer.so"
    "-DSDL2_MIXER_INCLUDE_DIR=${SDL2_mixer.dev}/include/SDL2"
    # Set SDL variables that the build system expects
    "-DSDL_FOUND=TRUE"
    "-DSDL_INCLUDE_DIRS=${SDL2.dev}/include/SDL2"
    "-DSDL_LIBRARIES=${SDL2}/lib/libSDL2.so"
    "-DSDL_MIXER_DEPS=${SDL2_mixer}/lib/libSDL2_mixer.so"
  ];

  installPhase = let
    installIcon = resolution: ''
      install -TDm 644 ./packaging/flatpak/icons/${resolution}.png \
        $out/share/icons/hicolor/${resolution}x${resolution}/apps/org.openjkdf2.OpenJKDF2.png
    '';
    iconInstallation = (lib.concatMapStringsSep "\n" installIcon [
      "16" "24" "32" "48" "64" "96" "128" "192" "256" "384" "512"
    ]);
  in ''
    runHook preInstall

    install -Dm 644 ./packaging/flatpak/org.openjkdf2.OpenJKDF2.desktop \
      -t $out/share/applications/
    ${iconInstallation}

    runHook postInstall
  '';

  meta = {
    description = "A cross-platform reimplementation of JKDF2 in C";
    longDescription = ''
      Open-source re-implementation of "Jedi Knight: Dark Forces II" (JKDF2).
    '';
    homepage = "https://github.com/shinyquagsire23/OpenJKDF2";
    downloadPage = "https://github.com/shinyquagsire23/OpenJKDF2/releases";
    changelog = "https://github.com/shinyquagsire23/OpenJKDF2/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd0; # TODO: It uses a modified form of bsd0
    maintainers = with lib.maintainers; [];
    mainProgram = "openjkdf2";
    platforms = lib.platforms.linux;
  };
})
